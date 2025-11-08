#!/bin/bash
set -e

# Log everything
exec > >(tee /var/log/user-data.log)
exec 2>&1

echo "Starting user-data script at $(date)"

# Update system
echo "Updating system packages..."
yum update -y

# Install Docker
echo "Installing Docker..."
yum install -y docker
systemctl start docker
systemctl enable docker

# Add ec2-user to docker group
usermod -a -G docker ec2-user

# Install AWS CLI v2 (if not already installed)
if ! command -v aws &> /dev/null; then
    echo "Installing AWS CLI..."
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    yum install -y unzip
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip
fi

# Login to ECR
echo "Logging into ECR..."
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin 905418288378.dkr.ecr.us-west-2.amazonaws.com

# Pull and run the Flask container
echo "Running Flask container..."
docker run -d \
  --name flask-app \
  --restart always \
  -p 5000:5000 \
  -e DB_HOST="${db_endpoint}" \
  -e DB_USER="${db_username}" \
  -e DB_PASSWORD="${db_password}" \
  -e DB_NAME="${db_name}" \
  905418288378.dkr.ecr.us-west-2.amazonaws.com/flask-app:latest

# Wait for container to start
echo "Waiting for container to be ready..."
sleep 15

# Check if container is running
if docker ps | grep -q flask-app; then
    echo "✅ Flask container is running"
    docker logs flask-app
else
    echo "❌ Flask container failed to start"
    docker logs flask-app
    exit 1
fi

# Health check
echo "Performing health check..."
for i in {1..10}; do
    if curl -f http://localhost:5000/; then
        echo "✅ Health check passed!"
        break
    else
        echo "Attempt $i: Health check failed, retrying in 5 seconds..."
        sleep 5
    fi
done

echo "User-data script completed at $(date)"
