## Count mutating API calls made by IAM Identity Center (SSO) users within the organization trail
resource "aws_cloudwatch_log_metric_filter" "sso_user_changes" {
  count = var.enable_sso_change_alarm ? 1 : 0

  name           = var.sso_change_alarm.name
  log_group_name = var.organization_log_group_name
  pattern        = local.sso_change_alarm_pattern

  metric_transformation {
    name          = "SSOUserChanges"
    namespace     = var.sso_change_alarm.namespace
    value         = "1"
    default_value = "0"
  }

  lifecycle {
    precondition {
      condition     = length(local.sso_change_alarm_pattern) <= 1024
      error_message = "The SSO change alarm filter pattern exceeds the CloudWatch Logs limit of 1024 characters; reduce sso_change_alarm.permission_sets or sso_change_alarm.excluded_event_names."
    }
  }

  provider = aws.management
}

## Alarm and notify when an SSO user makes a change
resource "aws_cloudwatch_metric_alarm" "sso_user_changes" {
  count = var.enable_sso_change_alarm ? 1 : 0

  alarm_name          = var.sso_change_alarm.name
  alarm_description   = "An IAM Identity Center (SSO) user made a mutating API call. Run the '${var.sso_change_alarm.name}' Logs Insights query to identify the user and change."
  alarm_actions       = [module.notifications.sns_topic_arn]
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.sso_change_alarm.evaluation_periods
  metric_name         = aws_cloudwatch_log_metric_filter.sso_user_changes[0].metric_transformation[0].name
  namespace           = var.sso_change_alarm.namespace
  period              = var.sso_change_alarm.period
  statistic           = "Sum"
  tags                = local.tags
  threshold           = var.sso_change_alarm.threshold
  treat_missing_data  = "notBreaching"

  provider = aws.management
}

## Saved Logs Insights query to investigate who made the changes
resource "aws_cloudwatch_query_definition" "sso_user_changes" {
  count = var.enable_sso_change_alarm ? 1 : 0

  name            = var.sso_change_alarm.name
  log_group_names = [var.organization_log_group_name]
  query_string    = local.sso_change_alarm_query

  provider = aws.management
}
