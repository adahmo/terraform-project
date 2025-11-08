# 🐳 Docker Deployment Guide (Test Environment)

## Quick Start (3 Simple Steps)

### Step 1: Build and Push Docker Image to ECR
```powershell
.\docker-deploy.ps1
```

This script will:
- ✅ Create ECR repository (if needed)
- ✅ Build your Flask app Docker image
- ✅ Push image to AWS ECR

### Step 2: Update User-Data Script
```powershell
cp user-data-docker.sh user-data.sh
```

### Step 3: Deploy Infrastructure
```powershell
terraform apply -auto-approve
```

That's it! Your containerized Flask app will be deployed! 🎉

---

## What Changed?

### 1. **Dockerfile** (already existed in `app_python_mysql/`)
- Packages your Flask app into a container
- Includes all dependencies from `requirements.txt`
- Exposes port 5000

### 2. **user-data-docker.sh** (NEW)
- Installs Docker on EC2
- Logs into AWS ECR
- Pulls your container image
- Runs container with environment variables:
  - `DB_HOST` - RDS endpoint
  - `DB_USER` - Database username
  - `DB_PASSWORD` - Database password
  - `DB_NAME` - Database name

### 3. **EC2 IAM Role** (automatically added)
- Allows EC2 to pull images from ECR
- No manual AWS credentials needed!

---

## Architecture

```
┌─────────────────────────────────────────────────┐
│              Application Load Balancer          │
│            (production-alb-*.elb.aws.com)       │
└─────────────────┬───────────────────────────────┘
                  │
        ┌─────────┴─────────┐
        │                   │
┌───────▼──────┐   ┌───────▼──────┐
│   EC2 #1     │   │   EC2 #2     │
│  ┌────────┐  │   │  ┌────────┐  │
│  │ Docker │  │   │  │ Docker │  │
│  │ Flask  │  │   │  │ Flask  │  │
│  │  App   │  │   │  │  App   │  │
│  └────────┘  │   │  └────────┘  │
└──────────────┘   └──────────────┘
        │                   │
        └─────────┬─────────┘
                  │
        ┌─────────▼──────────┐
        │   RDS MySQL 8.0    │
        │ (private subnet)   │
        └────────────────────┘
```

---

## Benefits of This Approach

✅ **Simple** - Minimal changes to existing code
✅ **Consistent** - Same environment everywhere
✅ **Fast Deployments** - Just push new image and redeploy
✅ **Easy Rollback** - Revert to previous image tag
✅ **No Manual Setup** - Everything automated in user-data
✅ **Test Environment Ready** - Perfect for testing!

---

## Verify Deployment

### 1. Check Docker Container Status
```powershell
# SSH into EC2 instance (if you have SSH access)
ssh -i my-terraform-key.pem ec2-user@<ec2-public-ip>

# Check container status
docker ps

# View container logs
docker logs flask-app
```

### 2. Check Application via Load Balancer
```powershell
# Get ALB endpoint from Terraform output
terraform output alb_dns_name

# Test the endpoint
curl http://<alb-dns-name>
```

### 3. Check EC2 Instance Logs
```powershell
# View user-data execution logs
aws ec2 get-console-output --instance-id <instance-id> --region us-west-2 --latest --output text
```

---

## Updating Your Application

When you make code changes:

```powershell
# 1. Rebuild and push image
.\docker-deploy.ps1

# 2. Recreate EC2 instances to pull new image
terraform taint 'module.ec2.aws_instance.ec2_instances[0]'
terraform taint 'module.ec2.aws_instance.ec2_instances[1]'
terraform apply -auto-approve
```

**Alternative (faster):** SSH into instances and update manually:
```bash
docker pull 905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest
docker stop flask-app
docker rm flask-app
docker run -d --name flask-app --restart always -p 5000:5000 \
  -e DB_HOST=<endpoint> -e DB_USER=<user> -e DB_PASSWORD=<pass> -e DB_NAME=<db> \
  905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest
```

---

## Troubleshooting

### Container Not Starting?
```bash
# Check container logs
docker logs flask-app

# Check if container exists
docker ps -a

# Restart container
docker restart flask-app
```

### Can't Pull from ECR?
```bash
# Check IAM role attached
aws sts get-caller-identity

# Manual ECR login
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 905418288378.dkr.ecr.us-west-2.amazonaws.com
```

### Health Check Failing?
```bash
# Test locally on EC2
curl http://localhost:5000/

# Check if port is listening
netstat -tlnp | grep 5000

# Check database connectivity
mysql -h <rds-endpoint> -u <user> -p
```

---

## Clean Up

To destroy everything:
```powershell
terraform destroy -auto-approve
```

To delete ECR repository:
```powershell
aws ecr delete-repository --repository-name flask-app --region us-west-2 --force
```

---

## Next Steps

Once this works, you can:
- 🚀 Add CI/CD pipeline (GitHub Actions)
- 📊 Add container monitoring (CloudWatch Container Insights)
- 🔄 Implement blue-green deployments
- 🎯 Move to ECS Fargate for serverless containers
- 🔒 Use Secrets Manager for database password

Happy Testing! 🎉
