output "vpc_flow_log_cloudwatch_log_group_name" {
  description = "The name of the CloudWatch log group for VPC flow logs"
  value       = aws_cloudwatch_log_group.vpc_flow_log.arn
}

output "cloudwatch_log_group_arns" {
  description = "A map of CloudWatch log group ARNs keyed by their names"
  value       = { for k, v in aws_cloudwatch_log_group.this : k => v.arn }
}

output "cloudwatch_log_group_names" {
  description = "A map of CloudWatch log group names keyed by their names"
  value       = { for k, v in aws_cloudwatch_log_group.this : k => v.name }
}
