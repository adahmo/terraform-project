# ========================================
# ESSENTIAL RESOURCES CREATED
# ========================================

# Load Balancer
output "load_balancer_endpoint" {
  description = "Load Balancer DNS endpoint"
  value       = module.loadbalancer.lb_dns_name
}

# VPC
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

# Subnets
output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = [aws_subnet.pub-subnet1.id, aws_subnet.pub-subnet2.id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = [aws_subnet.priv-subnet1.id, aws_subnet.priv-subnet2.id]
}

# EC2 Instances
output "ec2_instance_ids" {
  description = "EC2 instance IDs"
  value       = module.ec2.instance_ids
}

# S3 Buckets
output "s3_bucket_names" {
  description = "S3 bucket names"
  value       = module.s3.bucket_names
}

# IAM Users
output "iam_user_names" {
  description = "IAM user names"
  value       = module.iam.user_names
}

# Database
output "database_endpoint" {
  description = "RDS database endpoint"
  value       = module.rds.db_endpoint
}

# Security Groups
output "ec2_security_group_id" {
  description = "EC2 security group ID"
  value       = module.ec2.security_group_id
}

output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = module.loadbalancer.security_group_id
}

output "rds_security_group_id" {
  description = "RDS security group ID"
  value       = module.rds.db_security_group_id
}
