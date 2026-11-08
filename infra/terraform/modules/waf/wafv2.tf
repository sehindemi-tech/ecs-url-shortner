resource "aws_wafv2_web_acl" "this" {
  name_prefix = "${var.project_settings.project_name}-${var.project_settings.environment}-waf-"
  description = "WAF for the ${var.project_settings.project_name} project"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_settings.project_name}-${var.project_settings.environment}-web-acls"
    sampled_requests_enabled   = true
  }

  dynamic "rule" {
    for_each = var.managed_rule_groups

    content {
      name     = rule.key
      priority = rule.value.priority

      statement {
        managed_rule_group_statement {
          name        = rule.key
          vendor_name = rule.value.vendor_name
        }
      }

      override_action {
        none {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.project_settings.project_name}-${var.project_settings.environment}-${rule.key}"
        sampled_requests_enabled   = true
      }
    }
  }
}



resource "aws_wafv2_web_acl_association" "this" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.this.arn
}
