output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = aws_instance.ec2_instances[*].id
}

output "instance_public_ips" {
  description = "List of public IP addresses"
  value       = aws_instance.ec2_instances[*].public_ip
}

output "instance_private_ips" {
  description = "List of private IP addresses"
  value       = aws_instance.ec2_instances[*].private_ip
}

output "security_group_id" {
  description = "Security group ID for EC2 instances"
  value       = aws_security_group.ec2_sg.id
}
