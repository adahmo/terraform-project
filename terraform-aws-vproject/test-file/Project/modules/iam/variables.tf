variable "user_count" {
  description = "Number of IAM users to create"
  type        = number
  default     = 5
  
  validation {
    condition     = var.user_count > 0 && var.user_count <= 100
    error_message = "User count must be between 1 and 100."
  }
}

variable "user_names" {
  description = "List of IAM user names"
  type        = list(string)
  default     = ["user-1", "user-2", "user-3", "user-4", "user-5"]
  
  validation {
    condition     = length(var.user_names) > 0
    error_message = "At least one user name must be provided."
  }
}

variable "user_name_prefix" {
  description = "Prefix for IAM user names (deprecated - use user_names instead)"
  type        = string
  default     = "developer"
}

variable "create_console_access" {
  description = "Create console access for users"
  type        = bool
  default     = false
}

variable "create_access_keys" {
  description = "Create access keys for users (WARNING: Keys stored in state file)"
  type        = bool
  default     = false
}

variable "store_keys_in_secrets_manager" {
  description = "Store access keys in AWS Secrets Manager"
  type        = bool
  default     = true
}

variable "secret_prefix" {
  description = "Prefix for secrets in Secrets Manager"
  type        = string
  default     = "myapp"
}

variable "force_destroy" {
  description = "Allow user deletion even if it has non-Terraform-managed keys"
  type        = bool
  default     = false
}

variable "attach_policy" {
  description = "Attach a single policy to users"
  type        = bool
  default     = false
}

variable "policy_arn" {
  description = "ARN of the policy to attach"
  type        = string
  default     = ""
}

variable "policy_arns" {
  description = "List of policy ARNs to attach to all users"
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
