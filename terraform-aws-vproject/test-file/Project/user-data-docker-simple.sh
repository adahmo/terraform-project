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

# Create a simple Python HTTP server container inline
echo "Creating and running simple Python HTTP server in Docker..."
docker run -d \
  --name python-server \
  --restart always \
  -p 5000:5000 \
  python:3.9-slim \
  python3 -m http.server 5000

# Wait for container to start
echo "Waiting for container to be ready..."
sleep 10

# Check if container is running
if docker ps | grep -q python-server; then
    echo "✅ Python server container is running"
    docker logs python-server
else
    echo "❌ Python server container failed to start"
    docker logs python-server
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
