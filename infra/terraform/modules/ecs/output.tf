output "execution_role_arns" {
  description = "Execution role ARNs keyed by service name."
  value       = { for key, role in aws_iam_role.ecs_execution : key => role.arn }
}

output "task_role_arns" {
  description = "Task role ARNs keyed by service name."
  value       = { for key, role in aws_iam_role.ecs_task : key => role.arn }
}
