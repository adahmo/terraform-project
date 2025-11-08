variable "dashboard_name" {
  description = "Name of CloudWatch dashboard"
  type        = string
  default     = "infrastructure-dashboard"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "instance_ids" {
  description = "List of EC2 instance IDs to monitor"
  type        = list(string)
  default     = []
}

variable "alarm_name_prefix" {
  description = "Prefix for alarm names"
  type        = string
  default     = "infrastructure"
}

variable "cpu_threshold" {
  description = "CPU utilization threshold for alarms"
  type        = number
  default     = 80
}

variable "unhealthy_host_threshold" {
  description = "Threshold for unhealthy host count"
  type        = number
  default     = 1
}

variable "enable_lb_alarms" {
  description = "Enable load balancer alarms"
  type        = bool
  default     = false
}

variable "load_balancer_arn_suffix" {
  description = "Load balancer ARN suffix for alarms"
  type        = string
  default     = ""
}

variable "alarm_actions" {
  description = "List of ARNs to notify when alarm triggers"
  type        = list(string)
  default     = []
}

variable "create_sns_topic" {
  description = "Create SNS topic for alarms"
  type        = bool
  default     = true
}

variable "alarm_email" {
  description = "Email address for alarm notifications"
  type        = string
  default     = ""
  
  validation {
    condition     = var.alarm_email == "" || can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.alarm_email))
    error_message = "Alarm email must be a valid email address."
  }
}

variable "enable_rds_alarms" {
  description = "Enable RDS-specific alarms"
  type        = bool
  default     = false
}

variable "rds_instance_ids" {
  description = "List of RDS instance IDs to monitor"
  type        = list(string)
  default     = []
}

variable "rds_cpu_threshold" {
  description = "RDS CPU utilization threshold percentage"
  type        = number
  default     = 80
}

variable "rds_storage_threshold_bytes" {
  description = "RDS free storage threshold in bytes (e.g., 10GB = 10737418240)"
  type        = number
  default     = 10737418240  # 10 GB
}

variable "sns_kms_key_id" {
  description = "KMS key ID for SNS topic encryption"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
