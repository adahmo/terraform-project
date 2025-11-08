variable "secret_prefix" {
  description = "Prefix for secret names"
  type        = string
  default     = "myapp"
}

variable "secret_names" {
  description = "List of secret names to create"
  type        = list(string)
  default     = []
}

variable "secret_descriptions" {
  description = "List of descriptions for secrets"
  type        = list(string)
  default     = []
}

variable "secret_values" {
  description = "List of secret values (as maps)"
  type        = list(map(string))
  default     = []
  sensitive   = true
}

variable "recovery_window_in_days" {
  description = "Recovery window in days (0 for immediate deletion)"
  type        = number
  default     = 30
  
  validation {
    condition     = var.recovery_window_in_days >= 7 && var.recovery_window_in_days <= 30
    error_message = "Recovery window must be between 7 and 30 days."
  }
}

variable "kms_key_id" {
  description = "KMS key ID for secret encryption (uses default aws/secretsmanager if not specified)"
  type        = string
  default     = ""
}

# Database secret variables
variable "create_db_secret" {
  description = "Create database credentials secret"
  type        = bool
  default     = true
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = ""
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = ""
  sensitive   = true
}

variable "db_host" {
  description = "Database host"
  type        = string
  default     = ""
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 3306
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = ""
}

# API secret variables
variable "create_api_secret" {
  description = "Create API keys secret"
  type        = bool
  default     = true
}

variable "api_keys" {
  description = "Map of API keys"
  type        = map(string)
  default     = {}
  sensitive   = true
}

# IAM policy
variable "create_iam_policy" {
  description = "Create IAM policy for reading secrets"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
