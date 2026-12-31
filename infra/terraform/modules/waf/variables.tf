variable "project_settings" {
  description = "The Project setting for the url-shortner"

  type = object({
    aws_region                 = string
    github_org                 = string
    project_name               = string
    github_repo                = string
    environment                = string
    github_repository_id       = string
    github_repository_owner_id = string
  })
}

variable "managed_rule_groups" {
  description = "List of WAF rules to apply"

  type = map(object({
    priority    = number
    vendor_name = string
  }))
}

variable "alb_arn" {
  description = "The ARN of the ALB to associate with the WAF"
  type        = string
}

variable "waf_cloudwatch_logs" {
  description = "Configuration for WAF CloudWatch logs"

  type = object({
    log_retention_days = number
    log_group_kms_arn  = string
  })
}
