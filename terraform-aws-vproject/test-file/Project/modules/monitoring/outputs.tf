output "dashboard_arn" {
  description = "ARN of CloudWatch dashboard"
  value       = aws_cloudwatch_dashboard.main.dashboard_arn
}

output "sns_topic_arn" {
  description = "ARN of SNS topic for alarms"
  value       = var.create_sns_topic ? aws_sns_topic.alarms[0].arn : ""
}

output "alarm_arns" {
  description = "List of CloudWatch alarm ARNs"
  value       = aws_cloudwatch_metric_alarm.high_cpu[*].arn
}
