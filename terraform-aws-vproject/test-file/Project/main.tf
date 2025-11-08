# Main Terraform Configuration
# This file orchestrates all modules

# Data source to get latest Amazon Linux AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# S3 Module - Create 3 buckets (2nd one for state file)
module "s3" {
  source = "./modules/s3"

  bucket_count               = 3
  bucket_name_prefix         = var.s3_bucket_prefix
  enable_versioning          = true
  enable_encryption          = true
  block_public_access        = true
  create_dynamodb_lock_table = true
  dynamodb_table_name        = var.dynamodb_table_name
  common_tags                = var.common_tags
}

# IAM Module - Create 5 users
module "iam" {
  source = "./modules/iam"

  user_count                      = 5
  user_names                      = var.iam_user_names
  create_console_access           = true
  create_access_keys              = true
  store_keys_in_secrets_manager   = false  # Disabled to avoid cross-account secret access issues
  common_tags                     = var.common_tags
}

# EC2 Module - Create 2 instances in public subnets
module "ec2" {
  source = "./modules/ec2"

  instance_count          = 2
  ami_id                  = data.aws_ami.amazon_linux.id
  instance_type           = var.instance_type
  subnet_ids              = [aws_subnet.pub-subnet1.id, aws_subnet.pub-subnet2.id]
  vpc_id                  = aws_vpc.main.id
  instance_name_prefix    = var.ec2_instance_prefix
  key_name                = var.key_name
  ssh_cidr_blocks         = var.ssh_cidr_blocks
  allow_http_from_anywhere = true  # Temporarily allow HTTP from anywhere (should restrict to ALB SG in production)
  common_tags             = var.common_tags
}

# Load Balancer Module
module "loadbalancer" {
  source = "./modules/loadbalancer"

  lb_name                    = var.lb_name
  subnet_ids                 = [aws_subnet.pub-subnet1.id, aws_subnet.pub-subnet2.id]
  vpc_id                     = aws_vpc.main.id
  target_instance_ids        = module.ec2.instance_ids
  target_port                = 5000  # Flask runs on port 5000
  health_check_path          = "/"   # Flask health check endpoint
  enable_deletion_protection = false
  common_tags                = var.common_tags
}

# Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"

  dashboard_name            = var.dashboard_name
  region                    = var.aws_region
  instance_ids              = module.ec2.instance_ids
  alarm_name_prefix         = var.alarm_prefix
  cpu_threshold             = 80
  enable_lb_alarms          = true
  load_balancer_arn_suffix  = split("/", module.loadbalancer.lb_arn)[1]
  create_sns_topic          = true
  alarm_email               = var.alarm_email
  alarm_actions             = module.monitoring.sns_topic_arn != "" ? [module.monitoring.sns_topic_arn] : []
  common_tags               = var.common_tags
}

# RDS MySQL Module - Subnet group spans both AZs, but instance runs in priv-subnet2 (us-west-2b)
module "rds" {
  source = "./modules/rds"

  db_identifier           = var.db_identifier
  vpc_id                  = aws_vpc.main.id
  subnet_ids              = [aws_subnet.priv-subnet1.id, aws_subnet.priv-subnet2.id]  # Required: must cover 2+ AZs
  allowed_security_groups = [module.ec2.security_group_id]
  
  preferred_availability_zone = aws_subnet.priv-subnet2.availability_zone  # Force to run in subnet 4's AZ
  
  engine_version          = var.db_engine_version
  instance_class          = var.db_instance_class
  allocated_storage       = var.db_allocated_storage
  storage_encrypted       = true
  
  db_name                 = var.db_name
  master_username         = var.db_master_username
  master_password         = var.db_master_password
  
  multi_az                = var.db_multi_az
  backup_retention_period = var.db_backup_retention
  skip_final_snapshot     = var.db_skip_final_snapshot
  
  common_tags             = var.common_tags
}

# Secrets Manager Module - Store sensitive data
module "secrets" {
  source = "./modules/secrets"

  secret_prefix           = var.secret_prefix
  recovery_window_in_days = var.secret_recovery_window
  
  # Database credentials secret
  create_db_secret = true
  db_username      = var.db_master_username
  db_password      = var.db_master_password
  db_host          = module.rds.db_address
  db_port          = module.rds.db_port
  db_name          = var.db_name
  
  # API keys secret - DISABLED to avoid cross-account issues
  create_api_secret = false
  api_keys          = var.api_keys
  
  # Custom secrets
  secret_names        = var.custom_secret_names
  secret_descriptions = var.custom_secret_descriptions
  secret_values       = var.custom_secret_values
  
  create_iam_policy = true
  common_tags       = var.common_tags
}