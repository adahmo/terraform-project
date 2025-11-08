# AWS Region
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-west-2"
}

# S3 Configuration
variable "s3_bucket_prefix" {
  description = "Prefix for S3 bucket names"
  type        = string
  default     = "my-project-bucket"
}

variable "dynamodb_table_name" {
  description = "Name of DynamoDB table for state locking"
  type        = string
  default     = "terraform-state-lock"
}

# IAM Configuration
variable "iam_user_prefix" {
  description = "Prefix for IAM user names (deprecated)"
  type        = string
  default     = "developer"
}

variable "iam_user_names" {
  description = "List of IAM user names to create"
  type        = list(string)
  default     = ["Ibrahim", "Ron", "Sandip", "Klaudio", "Teyfik"]
}

# EC2 Configuration
variable "ec2_instance_prefix" {
  description = "Prefix for EC2 instance names"
  type        = string
  default     = "web-server"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "EC2 SSH key pair name"
  type        = string
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed for SSH"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# Load Balancer Configuration
variable "lb_name" {
  description = "Name for the load balancer"
  type        = string
  default     = "app-load-balancer"
}

# Monitoring Configuration
variable "dashboard_name" {
  description = "CloudWatch dashboard name"
  type        = string
  default     = "infrastructure-dashboard"
}

variable "alarm_prefix" {
  description = "Prefix for CloudWatch alarms"
  type        = string
  default     = "infrastructure"
}

variable "alarm_email" {
  description = "Email for alarm notifications"
  type        = string
  default     = ""
}

# RDS MySQL Configuration
variable "db_identifier" {
  description = "Identifier for RDS instance"
  type        = string
  default     = "mysql-database"
}

variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.0.35"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "myappdb"
}

variable "db_master_username" {
  description = "Master username for database"
  type        = string
  default     = "admin"
}

variable "db_master_password" {
  description = "Master password for database"
  type        = string
  sensitive   = true
}

variable "db_multi_az" {
  description = "Enable Multi-AZ for RDS"
  type        = bool
  default     = false
}

variable "db_backup_retention" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = false
}

# Secrets Manager Configuration
variable "secret_prefix" {
  description = "Prefix for secret names"
  type        = string
  default     = "myapp"
}

variable "secret_recovery_window" {
  description = "Recovery window in days for deleted secrets"
  type        = number
  default     = 30
}

variable "api_keys" {
  description = "Map of API keys to store in Secrets Manager"
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "custom_secret_names" {
  description = "List of custom secret names"
  type        = list(string)
  default     = []
}

variable "custom_secret_descriptions" {
  description = "List of custom secret descriptions"
  type        = list(string)
  default     = []
}

variable "custom_secret_values" {
  description = "List of custom secret values as maps"
  type        = list(map(string))
  default     = []
  sensitive   = true
}
