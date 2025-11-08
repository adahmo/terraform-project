resource "aws_s3_bucket" "buckets" {
  count  = var.bucket_count
  bucket = "${var.bucket_name_prefix}-${count.index + 1}-${random_string.suffix[count.index].result}"

  force_destroy = var.force_destroy

  lifecycle {
    prevent_destroy = false  # Set to true in production for state bucket
  }

  tags = merge(
    var.common_tags,
    {
      Name    = "${var.bucket_name_prefix}-${count.index + 1}"
      Purpose = count.index == 1 ? "Terraform State" : "General"
    }
  )
}

resource "random_string" "suffix" {
  count   = var.bucket_count
  length  = 8
  special = false
  upper   = false
}

resource "aws_s3_bucket_versioning" "buckets_versioning" {
  count  = var.enable_versioning ? var.bucket_count : 0
  bucket = aws_s3_bucket.buckets[count.index].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "buckets_encryption" {
  count  = var.enable_encryption ? var.bucket_count : 0
  bucket = aws_s3_bucket.buckets[count.index].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "buckets_pab" {
  count  = var.block_public_access ? var.bucket_count : 0
  bucket = aws_s3_bucket.buckets[count.index].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle policy for cost optimization
resource "aws_s3_bucket_lifecycle_configuration" "buckets_lifecycle" {
  count  = var.enable_lifecycle_rules ? var.bucket_count : 0
  bucket = aws_s3_bucket.buckets[count.index].id

  rule {
    id     = "transition-old-versions"
    status = "Enabled"

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_transition {
      noncurrent_days = 90
      storage_class   = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = 365
    }
  }

  rule {
    id     = "delete-incomplete-uploads"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# Enable logging for state bucket (bucket index 1)
resource "aws_s3_bucket_logging" "state_bucket_logging" {
  count  = var.enable_logging && var.bucket_count > 1 && var.logging_target_bucket != "" ? 1 : 0
  bucket = aws_s3_bucket.buckets[1].id

  target_bucket = var.logging_target_bucket
  target_prefix = "state-bucket-logs/"
}

# DynamoDB table for state locking
resource "aws_dynamodb_table" "terraform_lock" {
  count        = var.create_dynamodb_lock_table ? 1 : 0
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = merge(
    var.common_tags,
    {
      Name    = var.dynamodb_table_name
      Purpose = "Terraform State Locking"
    }
  )
}
