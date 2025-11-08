resource "aws_secretsmanager_secret" "secrets" {
  count       = length(var.secret_names)
  name        = var.secret_names[count.index]
  description = length(var.secret_descriptions) > count.index ? var.secret_descriptions[count.index] : "Secret ${var.secret_names[count.index]}"

  recovery_window_in_days = var.recovery_window_in_days
  kms_key_id             = var.kms_key_id != "" ? var.kms_key_id : null

  tags = merge(
    var.common_tags,
    {
      Name = var.secret_names[count.index]
    }
  )
}

resource "aws_secretsmanager_secret_version" "secrets" {
  count         = length(var.secret_names)
  secret_id     = aws_secretsmanager_secret.secrets[count.index].id
  secret_string = jsonencode(var.secret_values[count.index])
}

# Secret for database credentials
resource "aws_secretsmanager_secret" "db_credentials" {
  count       = var.create_db_secret ? 1 : 0
  name        = "${var.secret_prefix}/database/credentials"
  description = "Database master credentials"

  recovery_window_in_days = var.recovery_window_in_days
  kms_key_id             = var.kms_key_id != "" ? var.kms_key_id : null

  tags = merge(
    var.common_tags,
    {
      Name    = "${var.secret_prefix}-database-credentials"
      Purpose = "Database Credentials"
    }
  )
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  count     = var.create_db_secret ? 1 : 0
  secret_id = aws_secretsmanager_secret.db_credentials[0].id
  secret_string = jsonencode({
    username = var.db_username
    password = var.db_password
    engine   = "mysql"
    host     = var.db_host
    port     = var.db_port
    dbname   = var.db_name
  })
}

# Secret for API keys
resource "aws_secretsmanager_secret" "api_keys" {
  count       = var.create_api_secret ? 1 : 0
  name        = "${var.secret_prefix}/api/keys"
  description = "API keys and tokens"

  recovery_window_in_days = var.recovery_window_in_days
  kms_key_id             = var.kms_key_id != "" ? var.kms_key_id : null

  tags = merge(
    var.common_tags,
    {
      Name    = "${var.secret_prefix}-api-keys"
      Purpose = "API Keys"
    }
  )
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  count     = var.create_api_secret ? 1 : 0
  secret_id = aws_secretsmanager_secret.api_keys[0].id
  secret_string = jsonencode(var.api_keys)
}

# IAM policy for EC2 instances to read secrets
resource "aws_iam_policy" "secrets_read" {
  count       = var.create_iam_policy ? 1 : 0
  name        = "${var.secret_prefix}-secrets-read-policy"
  description = "Allow reading secrets from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = concat(
          aws_secretsmanager_secret.secrets[*].arn,
          var.create_db_secret ? [aws_secretsmanager_secret.db_credentials[0].arn] : [],
          var.create_api_secret ? [aws_secretsmanager_secret.api_keys[0].arn] : []
        )
      }
    ]
  })

  tags = merge(
    var.common_tags,
    {
      Name = "${var.secret_prefix}-secrets-read-policy"
    }
  )
}
