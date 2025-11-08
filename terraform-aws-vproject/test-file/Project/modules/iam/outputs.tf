output "user_names" {
  description = "List of IAM user names"
  value       = aws_iam_user.users[*].name
}

output "user_arns" {
  description = "List of IAM user ARNs"
  value       = aws_iam_user.users[*].arn
}

output "user_unique_ids" {
  description = "List of IAM user unique IDs"
  value       = aws_iam_user.users[*].unique_id
}

output "access_key_secrets" {
  description = "Secret names containing access keys (if stored in Secrets Manager)"
  value       = var.create_access_keys && var.store_keys_in_secrets_manager ? aws_secretsmanager_secret.access_keys[*].name : []
}

output "access_key_ids" {
  description = "Access key IDs (WARNING: Sensitive - use Secrets Manager instead)"
  value       = var.create_access_keys ? aws_iam_access_key.users_key[*].id : []
  sensitive   = true
}

output "secret_access_keys" {
  description = "Secret access keys (WARNING: Sensitive - use Secrets Manager instead)"
  value       = var.create_access_keys ? aws_iam_access_key.users_key[*].secret : []
  sensitive   = true
}
