# Docker Deployment Script for Flask App
# This script builds and pushes your Flask app to AWS ECR

# Variables
$AWS_REGION = "us-west-2"
$AWS_ACCOUNT_ID = "905418288378"
$ECR_REPOSITORY = "flask-app"
$IMAGE_TAG = "latest"
$ECR_URI = "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPOSITORY"

Write-Host "🐳 Starting Docker deployment process..." -ForegroundColor Cyan

# Step 1: Create ECR repository (if it doesn't exist)
Write-Host "`n📦 Checking ECR repository..." -ForegroundColor Yellow
$repoExists = aws ecr describe-repositories --repository-names $ECR_REPOSITORY --region $AWS_REGION 2>$null
if (-not $repoExists) {
    Write-Host "Creating ECR repository: $ECR_REPOSITORY" -ForegroundColor Green
    aws ecr create-repository --repository-name $ECR_REPOSITORY --region $AWS_REGION --image-scanning-configuration scanOnPush=true
} else {
    Write-Host "✅ ECR repository already exists" -ForegroundColor Green
}

# Step 2: Login to ECR
Write-Host "`n🔐 Logging into ECR..." -ForegroundColor Yellow
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ ECR login failed!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Successfully logged into ECR" -ForegroundColor Green

# Step 3: Build Docker image
Write-Host "`n🔨 Building Docker image..." -ForegroundColor Yellow
Set-Location app_python_mysql
docker build -t ${ECR_REPOSITORY}:${IMAGE_TAG} .
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker build failed!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Docker image built successfully" -ForegroundColor Green

# Step 4: Tag image for ECR
Write-Host "`n🏷️  Tagging Docker image..." -ForegroundColor Yellow
docker tag ${ECR_REPOSITORY}:${IMAGE_TAG} ${ECR_URI}:${IMAGE_TAG}
Write-Host "✅ Image tagged: ${ECR_URI}:${IMAGE_TAG}" -ForegroundColor Green

# Step 5: Push to ECR
Write-Host "`n📤 Pushing image to ECR..." -ForegroundColor Yellow
docker push ${ECR_URI}:${IMAGE_TAG}
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker push failed!" -ForegroundColor Red
    exit 1
}
Write-Host "✅ Image pushed successfully to ECR" -ForegroundColor Green

# Go back to project root
Set-Location ..

Write-Host "`n🎉 Docker deployment completed successfully!" -ForegroundColor Cyan
Write-Host "`nImage URI: ${ECR_URI}:${IMAGE_TAG}" -ForegroundColor Yellow
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Copy user-data-docker.sh to user-data.sh" -ForegroundColor White
Write-Host "   cp user-data-docker.sh user-data.sh" -ForegroundColor Gray
Write-Host "2. Deploy infrastructure with Terraform" -ForegroundColor White
Write-Host "   terraform apply -auto-approve" -ForegroundColor Gray
