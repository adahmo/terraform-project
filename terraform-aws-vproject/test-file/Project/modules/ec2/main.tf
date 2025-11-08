
#aws ec2 create-key-pair --key-name my-terraform-key --region us-west-2 --query 'KeyMaterial' --output text > my-terraform-key.pem
#chmod 400 my-terraform-key.pem
resource "aws_instance" "ec2_instances" {
  count = var.instance_count

  ami                         = var.ami_id
  instance_type              = var.instance_type
  subnet_id                  = element(var.subnet_ids, count.index % length(var.subnet_ids))
  vpc_security_group_ids     = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                   = var.key_name
  iam_instance_profile       = aws_iam_instance_profile.ec2_profile.name
  user_data                  = var.user_data_script != "" ? var.user_data_script : (fileexists("${path.root}/user-data.sh") ? file("${path.root}/user-data.sh") : null)
  
  monitoring                 = var.enable_detailed_monitoring
  ebs_optimized             = var.enable_ebs_optimization

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"  # Enforce IMDSv2
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  root_block_device {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [ami]  # Prevent replacement on AMI updates
  }

  tags = merge(
    var.common_tags,
    {
      Name  = "${var.instance_name_prefix}-${count.index + 1}"
      Index = count.index + 1
    }
  )
}

resource "aws_security_group" "ec2_sg" {
  name_prefix = "${var.instance_name_prefix}-sg-"
  description = "Security group for EC2 instances"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.instance_name_prefix}-sg"
    }
  )
}

# Separate security group rules for better management
resource "aws_security_group_rule" "http_ingress_from_anywhere" {
  count             = var.allow_http_from_anywhere ? 1 : 0
  type              = "ingress"
  description       = "Flask app port from anywhere"
  from_port         = 5000
  to_port           = 5000
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ec2_sg.id
}

resource "aws_security_group_rule" "http_ingress_from_lb" {
  count                    = !var.allow_http_from_anywhere && var.lb_security_group_id != "" ? 1 : 0
  type                     = "ingress"
  description              = "Flask app port from Load Balancer"
  from_port                = 5000
  to_port                  = 5000
  protocol                 = "tcp"
  source_security_group_id = var.lb_security_group_id
  security_group_id        = aws_security_group.ec2_sg.id
}

resource "aws_security_group_rule" "https_ingress_from_anywhere" {
  count             = var.allow_https_from_anywhere ? 1 : 0
  type              = "ingress"
  description       = "HTTPS from anywhere"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ec2_sg.id
}

resource "aws_security_group_rule" "https_ingress_from_lb" {
  count                    = !var.allow_https_from_anywhere && var.lb_security_group_id != "" ? 1 : 0
  type                     = "ingress"
  description              = "HTTPS from Load Balancer"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = var.lb_security_group_id
  security_group_id        = aws_security_group.ec2_sg.id
}

resource "aws_security_group_rule" "ssh_ingress" {
  count             = length(var.ssh_cidr_blocks) > 0 ? 1 : 0
  type              = "ingress"
  description       = "SSH access - restrict to trusted IPs only"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.ssh_cidr_blocks
  security_group_id = aws_security_group.ec2_sg.id
}

resource "aws_security_group_rule" "egress_all" {
  type              = "egress"
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ec2_sg.id
}

# IAM Role for EC2 instances to access ECR
resource "aws_iam_role" "ec2_role" {
  name_prefix = "${var.instance_name_prefix}-role-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.common_tags,
    {
      Name = "${var.instance_name_prefix}-role"
    }
  )
}

# Attach ECR read-only policy
resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Attach SSM policy for session manager (optional)
resource "aws_iam_role_policy_attachment" "ssm_managed" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name_prefix = "${var.instance_name_prefix}-profile-"
  role        = aws_iam_role.ec2_role.name

  tags = merge(
    var.common_tags,
    {
      Name = "${var.instance_name_prefix}-profile"
    }
  )
}
