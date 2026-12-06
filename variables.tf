variable "aws_accounts" {
  description = "Map of AWS account names to their account IDs"
  type = object({
    audit_account_id = string
  })
}

variable "aws_support_stack_name" {
  description = "Name of the stackset used to deploy the aws support role"
  type        = string
  default     = "lz-aws-support-role"
}

variable "common_provider" {
  description = "The CI/CD identity provider used as the OIDC trust for all roles provisioned by this module"
  type        = string
  default     = "github"

  validation {
    condition     = contains(["github", "gitlab", "azuredevops"], var.common_provider)
    error_message = "Allowed values for common_provider are github, gitlab or azuredevops."
  }

}

variable "azuredevops_organization_id" {
  description = "The Azure DevOps organization ID (GUID, found under Organization Settings) used to build the OIDC issuer URL (https://vstoken.dev.azure.com/<organization_id>). Required when common_provider is 'azuredevops'. Repository values in var.repositories must then be formatted as '<organisation-name>/<project-name>/<service-connection-name>', and the read-only role for each repository requires a distinct '-ro' suffixed service connection."
  type        = string
  default     = null
}

variable "costs_boundary_name" {
  description = "Name of the IAM policy to use as a permissions boundary for cost-related roles"
  type        = string
  default     = "lz-costs-boundary"
}

variable "default_permissions_boundary_name" {
  description = "Name of the default IAM policy used by roles we provision"
  type        = string
  default     = "lz-base-default-boundary"
}

variable "aws_support_role_name" {
  description = "Name of the AWS Support role"
  type        = string
  default     = "AWSSupportAccessRole"
}

variable "enable_aws_support" {
  description = "Indicates if we should enable AWS Support role"
  type        = bool
  default     = true
}

variable "enable_cis_alarms" {
  description = "Indicates if we should enable CIS alerts"
  type        = bool
  default     = true
}

variable "notifications" {
  description = "Configuration for the notifications"
  type = object({
    # The name of the Lambda function to use for notifications
    lambda_name = optional(string, "lz-ca-notifications-slack")
    # A list of email addresses to send notifications to
    email = optional(object({
      # A list of email addresses to send notifications to
      addresses = list(string)
    }), null)
    # The configuration for Slack notifications
    slack = optional(object({
      # The webhook URL for Slack notifications
      webhook_url = string
    }), null)
    # The configuration for Microsoft Teams notifications
    teams = optional(object({
      # The webhook URL for Microsoft Teams notifications
      webhook_url = string
    }), null)
  })
  default = {
    lambda_name = "lz-ca-notifications-slack"
    email = {
      addresses = []
    }
    slack = null
    teams = null
  }
}

variable "breakglass_users" {
  description = "The number of breakglass users to create"
  type        = number
  default     = 2
}

variable "enable_breakglass" {
  description = "Indicates if we should enable breakglass users and group"
  type        = bool
  default     = false
}

variable "repositories" {
  description = "List of repository locations for the pipelines. Each 'url' field should be a Git repository URL when common_provider is 'github' or 'gitlab', or '<organisation-name>/<project-name>/<service-connection-name>' when common_provider is 'azuredevops'."
  type = object({
    accelerator = optional(object({
      # The URL for the repository containing the accelerator pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-accelerator")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    accounts = optional(object({
      # The URL for the repository containing the accounts pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-accounts")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    bootstrap = optional(object({
      # The URL for the repository containing the bootstrap pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-bootstrap")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    compliance = optional(object({
      # The URL for the repository containing the compliance pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-compliance")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    cost_management = optional(object({
      # The URL for the repository containing the cost management pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-cost-management")
      # A list of other repositories whom should have access to the terraform state 
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    identity = optional(object({
      # The URL for the repository containing the identity pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-identity")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
    organizations = optional(object({
      # The URL for the repository containing the organizations pipeline code. This should be a Git repository URL.
      url = string
      # The name of the IAM role to use when accessing the permissions
      role_name = optional(string, "lz-aws-organizations")
      # A list of other repositories whom should have access to the terraform state
      shared = optional(list(string), [])
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_read_permissions = optional(map(string), {})
      # A map of additional permissions (in the form of IAM policy actions) that should be added to the role
      additional_write_permissions = optional(map(string), {})
    }), null)
  })
  default = {}
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "organization_log_group_name" {
  description = "The name of the CloudWatch log group for the AWS Organization. If not provided, will use the default log group."
  type        = string
  default     = "aws-controltower/CloudTrailLogs"
}

variable "unauthorized_api_calls_extra_excluded_services" {
  description = "Optional list of additional AWS services to exclude from unauthorized API call metric filter."
  type        = list(string)
  default     = []
}

variable "enable_sso_change_alarm" {
  description = "Indicates if we should alarm when IAM Identity Center (SSO) users make mutating API calls, i.e. manual changes outside of the pipelines"
  type        = bool
  default     = false
}

variable "sso_change_alarm" {
  description = "Configuration for the IAM Identity Center (SSO) user change alarm, used when enable_sso_change_alarm is true"
  type = object({
    # The name of the metric filter, alarm and saved Logs Insights query
    name = optional(string, "lz-sso-user-changes")
    # The CloudWatch metric namespace to publish the metric into
    namespace = optional(string, "LandingZone/CloudAccess")
    # Restrict the alarm to these permission set names (e.g. AdministratorAccess); empty means all permission sets
    permission_sets = optional(list(string), [])
    # API event names to ignore; these are flagged as non read-only by CloudTrail but do not change resources
    excluded_event_names = optional(list(string), [
      "CreateSession",
      "PutCredentials",
      "ResumeSession",
      "SendHeartBeat",
      "StartQuery",
      "StartQueryExecution",
      "StartSession",
      "StopQuery",
      "StopQueryExecution",
      "TerminateSession",
    ])
    # Only count successful calls; when false, denied attempts (e.g. blocked by an SCP) also trigger the alarm
    successful_only = optional(bool, false)
    # The period in seconds over which the metric is evaluated
    period = optional(number, 300)
    # The number of periods over which the metric is compared to the threshold
    evaluation_periods = optional(number, 1)
    # The number of changes within a period which triggers the alarm
    threshold = optional(number, 1)
  })
  default = {}

  validation {
    condition     = alltrue([for name in var.sso_change_alarm.permission_sets : can(regex("^[\\w+=,.@-]{1,32}$", name))])
    error_message = "Each entry in sso_change_alarm.permission_sets must be a valid permission set name (1-32 characters of [A-Za-z0-9+=,.@_-])."
  }
}
