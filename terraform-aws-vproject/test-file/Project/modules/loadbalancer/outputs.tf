output "lb_id" {
  description = "Load balancer ID"
  value       = aws_lb.alb.id
}

output "lb_arn" {
  description = "Load balancer ARN"
  value       = aws_lb.alb.arn
}

output "lb_dns_name" {
  description = "DNS name of the load balancer"
  value       = aws_lb.alb.dns_name
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = aws_lb_target_group.tg.arn
}

output "lb_zone_id" {
  description = "Zone ID of the load balancer"
  value       = aws_lb.alb.zone_id
}

output "security_group_id" {
  description = "Security group ID of the load balancer"
  value       = aws_security_group.alb_sg.id
}

output "lb_arn_suffix" {
  description = "ARN suffix of the load balancer (for CloudWatch metrics)"
  value       = aws_lb.alb.arn_suffix
}
