# Docker Deployment Options for Python Flask App

## Overview
This guide provides 4 different approaches to containerize and deploy your Python Flask application with MySQL integration on AWS.

---

## Option 1: Docker with EC2 (Simplest)

### Architecture
- EC2 instances run Docker
- Container pulls from Docker Hub or ECR
- MySQL RDS remains separate
- ALB routes traffic to containers

### Steps

#### 1. Create Dockerfile
```dockerfile
# app_python_mysql/Dockerfile
FROM python:3.9-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application
COPY app.py .
COPY templates/ templates/

# Expose port
EXPOSE 5000

# Run application
CMD ["python", "app.py"]
```

#### 2. Create requirements.txt
```txt
Flask==2.3.0
pymysql==1.1.0
cryptography==41.0.0
```

#### 3. Build and Push to ECR
```powershell
# Login to ECR
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 905418288378.dkr.ecr.us-west-2.amazonaws.com

# Create ECR repository
aws ecr create-repository --repository-name flask-app --region us-west-2

# Build image
cd app_python_mysql
docker build -t flask-app .

# Tag image
docker tag flask-app:latest 905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest

# Push to ECR
docker push 905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest
```

#### 4. Update user-data.sh
```bash
#!/bin/bash
set -e

# Update system
yum update -y

# Install Docker
yum install -y docker
systemctl start docker
systemctl enable docker

# Login to ECR
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 905418288378.dkr.ecr.us-west-2.amazonaws.com

# Run container
docker run -d \
  --name flask-app \
  --restart always \
  -p 5000:5000 \
  -e DB_HOST="${db_endpoint}" \
  -e DB_USER="${db_username}" \
  -e DB_PASSWORD="${db_password}" \
  -e DB_NAME="${db_name}" \
  905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest

# Health check
sleep 10
curl -f http://localhost:5000/ || exit 1
```

### Pros
- ✅ Simple to implement
- ✅ Uses existing infrastructure
- ✅ Easy to rollback (just redeploy container)
- ✅ Consistent environment across instances

### Cons
- ❌ Manual container orchestration
- ❌ Need to manage Docker on each EC2
- ❌ No auto-scaling of containers

---

## Option 2: Amazon ECS with Fargate (Serverless)

### Architecture
- ECS Fargate (no EC2 management)
- ALB routes to ECS tasks
- MySQL RDS remains separate
- Auto-scaling based on CPU/memory

### Steps

#### 1. Create ECS Module
```hcl
# modules/ecs/main.tf
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-ecs-cluster"
  })
}

resource "aws_ecs_task_definition" "flask_app" {
  family                   = "${var.project_name}-flask-app"
  requires_compatibilities = ["FARGATE"]
  network_mode            = "awsvpc"
  cpu                     = 256
  memory                  = 512
  execution_role_arn      = aws_iam_role.ecs_execution.arn
  task_role_arn           = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "flask-app"
      image     = "${var.ecr_repository_url}:latest"
      cpu       = 256
      memory    = 512
      essential = true

      portMappings = [
        {
          containerPort = 5000
          hostPort      = 5000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "DB_HOST"
          value = var.db_endpoint
        },
        {
          name  = "DB_USER"
          value = var.db_username
        },
        {
          name  = "DB_NAME"
          value = var.db_name
        }
      ]

      secrets = [
        {
          name      = "DB_PASSWORD"
          valueFrom = var.db_password_secret_arn
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.flask_app.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "flask-app"
        }
      }

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:5000/ || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }
    }
  ])

  tags = var.common_tags
}

resource "aws_ecs_service" "flask_app" {
  name            = "${var.project_name}-flask-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.flask_app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.ecs_tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "flask-app"
    container_port   = 5000
  }

  depends_on = [var.alb_listener_arn]

  tags = var.common_tags
}

resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = 10
  min_capacity       = 2
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.flask_app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_policy_cpu" {
  name               = "${var.project_name}-cpu-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}

resource "aws_cloudwatch_log_group" "flask_app" {
  name              = "/ecs/${var.project_name}-flask-app"
  retention_in_days = 7

  tags = var.common_tags
}

resource "aws_security_group" "ecs_tasks" {
  name        = "${var.project_name}-ecs-tasks-sg"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow traffic from ALB"
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-ecs-tasks-sg"
  })
}

# IAM Roles
resource "aws_iam_role" "ecs_execution" {
  name = "${var.project_name}-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role" "ecs_task" {
  name = "${var.project_name}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}
```

#### 2. Update main.tf
```hcl
module "ecs" {
  source = "./modules/ecs"

  project_name           = var.project_name
  aws_region            = var.aws_region
  vpc_id                = aws_vpc.main.id
  private_subnet_ids    = aws_subnet.private[*].id
  target_group_arn      = module.loadbalancer.target_group_arn
  alb_listener_arn      = module.loadbalancer.listener_arn
  alb_security_group_id = module.loadbalancer.security_group_id
  ecr_repository_url    = "905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app"
  db_endpoint           = module.rds.endpoint
  db_username           = var.db_master_username
  db_name               = var.db_name
  db_password_secret_arn = module.secrets.db_password_secret_arn
  desired_count         = 2
  common_tags           = var.common_tags
}
```

### Pros
- ✅ No EC2 management (serverless)
- ✅ Auto-scaling built-in
- ✅ Pay only for what you use
- ✅ Better security (tasks in private subnets)
- ✅ Integrated with CloudWatch logs

### Cons
- ❌ More complex setup
- ❌ Cold start times
- ❌ Higher cost for low traffic

---

## Option 3: Amazon ECS with EC2 (Best of Both Worlds)

### Architecture
- ECS on EC2 instances (more control)
- Container orchestration by ECS
- EC2 auto-scaling group
- Cheaper than Fargate for consistent workloads

### Key Differences from Option 2
```hcl
# Use EC2 launch type instead of Fargate
resource "aws_ecs_service" "flask_app" {
  launch_type     = "EC2"  # Instead of FARGATE
  # Remove network_configuration block
  
  placement_strategies {
    type  = "spread"
    field = "instanceId"
  }
}

# Add ECS-optimized EC2 instances
resource "aws_launch_template" "ecs" {
  name_prefix   = "${var.project_name}-ecs-"
  image_id      = data.aws_ami.ecs_optimized.id
  instance_type = "t3.small"

  iam_instance_profile {
    name = aws_iam_instance_profile.ecs_instance.name
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    echo ECS_CLUSTER=${aws_ecs_cluster.main.name} >> /etc/ecs/ecs.config
  EOF
  )
}

data "aws_ami" "ecs_optimized" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-ecs-hvm-*-x86_64-ebs"]
  }
}
```

### Pros
- ✅ Lower cost than Fargate
- ✅ More control over instances
- ✅ Better for consistent workloads
- ✅ ECS handles container orchestration

### Cons
- ❌ Need to manage EC2 instances
- ❌ More complex than Option 1
- ❌ Need to maintain cluster

---

## Option 4: Docker Compose (Development/Small Scale)

### Architecture
- Single EC2 instance
- Docker Compose manages containers
- MySQL also in container (or keep RDS)
- Simple, good for dev/staging

### docker-compose.yml
```yaml
version: '3.8'

services:
  flask-app:
    build: ./app_python_mysql
    ports:
      - "5000:5000"
    environment:
      - DB_HOST=mysql
      - DB_USER=admin
      - DB_PASSWORD=${DB_PASSWORD}
      - DB_NAME=myappdb
    depends_on:
      - mysql
    restart: always
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:5000/"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s

  mysql:
    image: mysql:8.0
    environment:
      - MYSQL_ROOT_PASSWORD=${MYSQL_ROOT_PASSWORD}
      - MYSQL_DATABASE=myappdb
      - MYSQL_USER=admin
      - MYSQL_PASSWORD=${DB_PASSWORD}
    volumes:
      - mysql_data:/var/lib/mysql
    restart: always
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  mysql_data:
```

### user-data.sh for Docker Compose
```bash
#!/bin/bash
set -e

# Install Docker and Docker Compose
yum update -y
yum install -y docker git
systemctl start docker
systemctl enable docker

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Clone your app
cd /opt
git clone https://github.com/sandip9334/app_python_mysql.git
cd app_python_mysql

# Create .env file
cat > .env << EOF
DB_PASSWORD=${db_password}
MYSQL_ROOT_PASSWORD=${db_password}
EOF

# Start services
docker-compose up -d

# Wait for services to be healthy
sleep 30
curl -f http://localhost:5000/ || exit 1
```

### Pros
- ✅ Simplest Docker setup
- ✅ Great for development
- ✅ Single command deployment
- ✅ Easy to test locally

### Cons
- ❌ Single point of failure
- ❌ No auto-scaling
- ❌ Not recommended for production

---

## Comparison Matrix

| Feature | Option 1 (EC2) | Option 2 (Fargate) | Option 3 (ECS+EC2) | Option 4 (Compose) |
|---------|---------------|-------------------|-------------------|-------------------|
| **Complexity** | Low | High | Medium | Very Low |
| **Cost** | Medium | High | Low | Very Low |
| **Scalability** | Manual | Auto | Auto | None |
| **Management** | Medium | Low | Medium | High |
| **Production Ready** | ✅ | ✅✅✅ | ✅✅ | ❌ |
| **Best For** | Simple apps | Variable load | Consistent load | Dev/Testing |

---

## Recommended Approach

### For Your Use Case (Production Flask + MySQL):

**I recommend Option 2 (ECS Fargate)** because:
1. ✅ You already have RDS MySQL (keep it separate)
2. ✅ Auto-scaling matches variable traffic
3. ✅ No server management overhead
4. ✅ Better security (private subnets)
5. ✅ Easy updates and rollbacks
6. ✅ Integrated monitoring

### Quick Start with Option 1 (Fastest to implement):
If you want to deploy quickly with minimal changes, use **Option 1**:

```powershell
# 1. Build and push to ECR
cd app_python_mysql
docker build -t flask-app .
aws ecr create-repository --repository-name flask-app --region us-west-2
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 905418288378.dkr.ecr.us-west-2.amazonaws.com
docker tag flask-app:latest 905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest
docker push 905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest

# 2. Update user-data.sh (shown in Option 1 above)

# 3. Deploy
terraform apply -auto-approve
```

---

## Next Steps

Choose your option and let me know - I can:
1. Create all the necessary files (Dockerfile, docker-compose.yml, etc.)
2. Update your Terraform configuration
3. Provide deployment commands
4. Set up CI/CD pipeline for automated builds

Which option would you like to implement?
