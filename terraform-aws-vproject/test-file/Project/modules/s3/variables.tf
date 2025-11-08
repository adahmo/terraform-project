variable "bucket_count" {
  description = "Number of S3 buckets to create"
  type        = number
  default     = 3
}

variable "bucket_name_prefix" {
  description = "Prefix for S3 bucket names"
  type        = string
}

variable "enable_versioning" {
  description = "Enable versioning on buckets"
  type        = bool
  default     = true
}

variable "enable_encryption" {
  description = "Enable encryption on buckets"
  type        = bool
  default     = true
}

variable "block_public_access" {
  description = "Block public access to buckets"
  type        = bool
  default     = true
}

variable "create_dynamodb_lock_table" {
  description = "Create DynamoDB table for state locking"
  type        = bool
  default     = true
}

variable "dynamodb_table_name" {
  description = "Name of DynamoDB table for state locking"
  type        = string
  default     = "terraform-state-lock"
}

variable "force_destroy" {
  description = "Allow bucket deletion even if not empty (use with caution!)"
  type        = bool
  default     = false
}

variable "enable_lifecycle_rules" {
  description = "Enable lifecycle rules for cost optimization"
  type        = bool
  default     = true
}

variable "enable_logging" {
  description = "Enable S3 access logging"
  type        = bool
  default     = false
}

variable "logging_target_bucket" {
  description = "Target bucket for S3 access logs"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
