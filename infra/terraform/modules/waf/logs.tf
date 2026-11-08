resource "aws_cloudwatch_log_group" "waf" {
  name              = "aws-waf-logs-${var.project_settings.project_name}-${var.project_settings.environment}"
  retention_in_days = var.waf_cloudwatch_logs.log_retention_days
  kms_key_id        = var.waf_cloudwatch_logs.log_group_kms_arn
}

resource "aws_cloudwatch_log_resource_policy" "waf" {
  policy_name     = "aws-waf-logs-${var.project_settings.project_name}-${var.project_settings.environment}"
  policy_document = data.aws_iam_policy_document.waf_logs.json
}

resource "aws_wafv2_web_acl_logging_configuration" "waf" {
  resource_arn            = aws_wafv2_web_acl.this.arn
  log_destination_configs = [aws_cloudwatch_log_group.waf.arn]
}
