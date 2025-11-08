output "secret_arns" {
  description = "ARNs of all secrets"
  value       = aws_secretsmanager_secret.secrets[*].arn
}

output "secret_names" {
  description = "Names of all secrets"
  value       = aws_secretsmanager_secret.secrets[*].name
}

output "db_secret_arn" {
  description = "ARN of database credentials secret"
  value       = var.create_db_secret ? aws_secretsmanager_secret.db_credentials[0].arn : ""
}

output "db_secret_name" {
  description = "Name of database credentials secret"
  value       = var.create_db_secret ? aws_secretsmanager_secret.db_credentials[0].name : ""
}

output "api_secret_arn" {
  description = "ARN of API keys secret"
  value       = var.create_api_secret ? aws_secretsmanager_secret.api_keys[0].arn : ""
}

output "api_secret_name" {
  description = "Name of API keys secret"
  value       = var.create_api_secret ? aws_secretsmanager_secret.api_keys[0].name : ""
}

output "secrets_read_policy_arn" {
  description = "ARN of IAM policy for reading secrets"
  value       = var.create_iam_policy ? aws_iam_policy.secrets_read[0].arn : ""
}
