
locals {
  ## The account id for the audit account
  audit_account_id = var.aws_accounts.audit_account_id
  ## The account id of the management account
  management_account_id = data.aws_organizations_organization.current.master_account_id
  ## The current region name
  region = data.aws_region.current.region
  ## The current account id
  account_id = data.aws_caller_identity.current.account_id

  ## The name of the aws support stackset
  aws_support_stack_name = var.aws_support_stack_name
  ## The capabilities required for the aws support stackset
  aws_support_capabilities = ["CAPABILITY_IAM", "CAPABILITY_NAMED_IAM"]
  ## The parameters for the aws support stackset
  aws_support_parameters = {
    "RoleName" = var.aws_support_role_name
  }

  ## The tags to apply to all resources
  tags = var.tags

  ## The configuration for slack notifications
  notifications_slack = can(var.notifications.slack.webhook_url) ? {
    lambda_name        = "lz-slack-ca-notifications-${local.region}"
    lambda_description = "Lambda function to forward notifications to slack to an SNS topic"
    webhook_url        = var.notifications.slack.webhook_url
  } : null

  ## The configuration for ms team notifications
  notifications_teams = can(var.notifications.teams.webhook_url) ? {
    lambda_name        = "lz-teams-ca-notifications-${local.region}"
    lambda_description = "Lambda function to forward notifications to teams to an SNS topic"
    webhook_url        = var.notifications.teams.webhook_url
  } : null

  ## The configuration for email notifications
  notifications_email = can(var.notifications.email.addresses) ? {
    addresses = var.notifications.email.addresses
  } : null

  ## Name of the sns topic for notifications for budget and cost alerts
  notifications_sns_topic_name = "lz-cloudaccess-notifications"
}

locals {
  ## The CloudTrail field holding the IAM role name of the session; for IAM Identity Center
  ## sessions this is AWSReservedSSO_<PermissionSet>_<suffix>
  sso_change_alarm_role_field = "$.userIdentity.sessionContext.sessionIssuer.userName"

  ## Match all permission sets, or only those listed
  sso_change_alarm_principal_condition = length(var.sso_change_alarm.permission_sets) > 0 ? format("(%s)", join(" || ", [
    for name in var.sso_change_alarm.permission_sets : format("%s = \"AWSReservedSSO_%s_*\"", local.sso_change_alarm_role_field, name)
  ])) : format("(%s = \"AWSReservedSSO_*\")", local.sso_change_alarm_role_field)

  ## The conditions which together match a mutating API call made by an SSO user
  sso_change_alarm_conditions = concat(
    [
      local.sso_change_alarm_principal_condition,
      "($.readOnly IS FALSE)",
      "($.eventType = \"AwsApiCall\")",
    ],
    var.sso_change_alarm.successful_only ? ["($.errorCode NOT EXISTS)"] : [],
    [for name in var.sso_change_alarm.excluded_event_names : format("($.eventName != \"%s\")", name)],
  )

  ## The CloudWatch Logs metric filter pattern
  sso_change_alarm_pattern = format("{ %s }", join(" && ", local.sso_change_alarm_conditions))

  ## Logs Insights query used to identify who made the changes when the alarm fires
  sso_change_alarm_query = <<-EOT
    fields @timestamp, recipientAccountId, userIdentity.principalId, userIdentity.sessionContext.sessionIssuer.userName as permissionSet, eventSource, eventName, errorCode, sourceIPAddress
    | filter userIdentity.sessionContext.sessionIssuer.userName like /^AWSReservedSSO_/
    | filter readOnly = 0 and eventType = "AwsApiCall"
    | sort @timestamp desc
    | limit 200
  EOT
}
