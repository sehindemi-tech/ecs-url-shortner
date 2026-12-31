output "rds_secrets_arn" {
  description = "The ARN of the RDS secrets in Secrets Manager"
  value       = aws_secretsmanager_secret.rds_secrets.arn
}
