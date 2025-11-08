output "bucket_names" {
  description = "List of S3 bucket names"
  value       = aws_s3_bucket.buckets[*].id
}

output "bucket_arns" {
  description = "List of S3 bucket ARNs"
  value       = aws_s3_bucket.buckets[*].arn
}

output "terraform_state_bucket" {
  description = "Bucket for Terraform state (2nd bucket)"
  value       = length(aws_s3_bucket.buckets) > 1 ? aws_s3_bucket.buckets[1].id : ""
}

output "terraform_state_bucket_arn" {
  description = "ARN of Terraform state bucket"
  value       = length(aws_s3_bucket.buckets) > 1 ? aws_s3_bucket.buckets[1].arn : ""
}

output "dynamodb_table_name" {
  description = "Name of DynamoDB table for state locking"
  value       = var.create_dynamodb_lock_table ? aws_dynamodb_table.terraform_lock[0].name : ""
}

output "dynamodb_table_arn" {
  description = "ARN of DynamoDB table for state locking"
  value       = var.create_dynamodb_lock_table ? aws_dynamodb_table.terraform_lock[0].arn : ""
}
