# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = var.dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "EC2 CPU Utilization"
        }
      },
      {
        type = "metric"
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "ALB Response Time"
        }
      }
    ]
  })
}

# CloudWatch Alarm for High CPU
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count               = length(var.instance_ids)
  alarm_name          = "${var.alarm_name_prefix}-high-cpu-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = var.cpu_threshold
  alarm_description   = "This metric monitors EC2 CPU utilization"
  alarm_actions       = var.alarm_actions

  dimensions = {
    InstanceId = var.instance_ids[count.index]
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.alarm_name_prefix}-high-cpu-${count.index + 1}"
    }
  )
}

# CloudWatch Alarm for Load Balancer Unhealthy Hosts
resource "aws_cloudwatch_metric_alarm" "unhealthy_hosts" {
  count               = var.enable_lb_alarms ? 1 : 0
  alarm_name          = "${var.alarm_name_prefix}-unhealthy-hosts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = var.unhealthy_host_threshold
  alarm_description   = "Alert when unhealthy hosts detected"
  alarm_actions       = var.alarm_actions

  dimensions = {
    LoadBalancer = var.load_balancer_arn_suffix
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.alarm_name_prefix}-unhealthy-hosts"
    }
  )
}

# SNS Topic for Alarms
resource "aws_sns_topic" "alarms" {
  count             = var.create_sns_topic ? 1 : 0
  name              = "${var.alarm_name_prefix}-topic"
  kms_master_key_id = var.sns_kms_key_id != "" ? var.sns_kms_key_id : null

  tags = merge(
    var.common_tags,
    {
      Name = "${var.alarm_name_prefix}-topic"
    }
  )
}

resource "aws_sns_topic_subscription" "alarm_email" {
  count     = var.create_sns_topic && var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alarms[0].arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Additional RDS alarms
resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  count               = var.enable_rds_alarms && length(var.rds_instance_ids) > 0 ? length(var.rds_instance_ids) : 0
  alarm_name          = "${var.alarm_name_prefix}-rds-high-cpu-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.rds_cpu_threshold
  alarm_description   = "RDS CPU utilization is too high"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_ids[count.index]
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.alarm_name_prefix}-rds-high-cpu-${count.index + 1}"
    }
  )
}

resource "aws_cloudwatch_metric_alarm" "rds_storage" {
  count               = var.enable_rds_alarms && length(var.rds_instance_ids) > 0 ? length(var.rds_instance_ids) : 0
  alarm_name          = "${var.alarm_name_prefix}-rds-low-storage-${count.index + 1}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.rds_storage_threshold_bytes
  alarm_description   = "RDS storage space is running low"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = var.rds_instance_ids[count.index]
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.alarm_name_prefix}-rds-low-storage-${count.index + 1}"
    }
  )
}
