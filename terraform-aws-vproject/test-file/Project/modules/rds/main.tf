resource "aws_db_subnet_group" "mysql" {
  name_prefix = "${var.db_identifier}-"
  subnet_ids  = var.subnet_ids

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.db_identifier}-subnet-group"
    }
  )
}

resource "aws_security_group" "mysql" {
  name_prefix = "${var.db_identifier}-sg-"
  description = "Security group for MySQL RDS"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.db_identifier}-sg"
    }
  )
}

resource "aws_security_group_rule" "mysql_ingress" {
  count                    = length(var.allowed_security_groups)
  type                     = "ingress"
  description              = "MySQL access from application servers"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = var.allowed_security_groups[count.index]
  security_group_id        = aws_security_group.mysql.id
}

resource "aws_security_group_rule" "mysql_egress" {
  type              = "egress"
  description       = "Allow outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.mysql.id
}

resource "aws_db_instance" "mysql" {
  identifier     = var.db_identifier
  engine         = "mysql"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  kms_key_id           = var.kms_key_id != "" ? var.kms_key_id : null

  db_name  = var.db_name
  username = var.master_username
  password = var.master_password
  port     = 3306

  multi_az               = var.multi_az
  availability_zone      = var.multi_az ? null : var.preferred_availability_zone
  db_subnet_group_name   = aws_db_subnet_group.mysql.name
  vpc_security_group_ids = [aws_security_group.mysql.id]
  publicly_accessible    = false

  backup_retention_period = var.backup_retention_period
  backup_window          = var.backup_window
  maintenance_window     = var.maintenance_window
  copy_tags_to_snapshot  = true

  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.db_identifier}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"

  enabled_cloudwatch_logs_exports = var.enable_cloudwatch_logs ? ["error", "general", "slowquery"] : []
  
  performance_insights_enabled    = var.enable_performance_insights
  performance_insights_retention_period = var.enable_performance_insights ? var.performance_insights_retention : null

  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  deletion_protection       = var.deletion_protection

  lifecycle {
    ignore_changes = [
      password,  # Avoid replacement if password is changed in Secrets Manager
      final_snapshot_identifier
    ]
  }

  tags = merge(
    var.common_tags,
    {
      Name = var.db_identifier
    }
  )
}
