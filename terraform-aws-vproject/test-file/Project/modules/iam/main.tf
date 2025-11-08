resource "aws_iam_user" "users" {
  count = var.user_count
  name  = var.user_names[count.index]
  
  force_destroy = var.force_destroy

  tags = merge(
    var.common_tags,
    {
      Name = var.user_names[count.index]
    }
  )
}

resource "aws_iam_user_login_profile" "users_login" {
  count                   = var.create_console_access ? var.user_count : 0
  user                    = aws_iam_user.users[count.index].name
  password_reset_required = true

  lifecycle {
    ignore_changes = [
      password_reset_required,
      password_length
    ]
  }
}

resource "aws_iam_access_key" "users_key" {
  count = var.create_access_keys ? var.user_count : 0
  user  = aws_iam_user.users[count.index].name
}

# Store access keys in Secrets Manager for security
resource "aws_secretsmanager_secret" "access_keys" {
  count                   = var.create_access_keys && var.store_keys_in_secrets_manager ? var.user_count : 0
  name                    = "${var.secret_prefix}/iam-user/${var.user_names[count.index]}/access-key"
  description             = "Access key for IAM user ${var.user_names[count.index]}"
  recovery_window_in_days = 7

  tags = merge(
    var.common_tags,
    {
      Name = "${var.user_names[count.index]}-access-key"
    }
  )
}

resource "aws_secretsmanager_secret_version" "access_keys" {
  count     = var.create_access_keys && var.store_keys_in_secrets_manager ? var.user_count : 0
  secret_id = aws_secretsmanager_secret.access_keys[count.index].id
  secret_string = jsonencode({
    username   = var.user_names[count.index]
    access_key = aws_iam_access_key.users_key[count.index].id
    secret_key = aws_iam_access_key.users_key[count.index].secret
  })
}

resource "aws_iam_user_policy_attachment" "user_policy" {
  count      = var.attach_policy ? var.user_count : 0
  user       = aws_iam_user.users[count.index].name
  policy_arn = var.policy_arn
}

# Optional: Attach policies from list
resource "aws_iam_user_policy_attachment" "user_policies" {
  count      = var.user_count * length(var.policy_arns)
  user       = aws_iam_user.users[floor(count.index / length(var.policy_arns))].name
  policy_arn = var.policy_arns[count.index % length(var.policy_arns)]
}
