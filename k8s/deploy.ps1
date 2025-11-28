# Kubernetes Deployment Script for ShopVibe (PowerShell)
# This script helps deploy the application to Kubernetes on Windows

$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting ShopVibe Kubernetes Deployment..." -ForegroundColor Green

# Check if kubectl is available
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "Error: kubectl is not installed or not in PATH" -ForegroundColor Red
    exit 1
}

# Check if docker is available
$dockerAvailable = Get-Command docker -ErrorAction SilentlyContinue

# Function to wait for deployment
function Wait-ForDeployment {
    param($deployment)
    Write-Host "Waiting for $deployment to be ready..." -ForegroundColor Yellow
    kubectl wait --for=condition=available --timeout=300s deployment/$deployment
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Deployment $deployment failed to become ready" -ForegroundColor Red
        kubectl describe deployment $deployment
        exit 1
    }
    Write-Host "✓ $deployment is ready" -ForegroundColor Green
}

# Build images (optional)
if ($dockerAvailable) {
    $build = Read-Host "Do you want to build Docker images? (y/n)"
    if ($build -eq "y" -or $build -eq "Y") {
        Write-Host "Building Docker images..." -ForegroundColor Yellow

        $IMAGE_PREFIX = $env:IMAGE_PREFIX
        if (-not $IMAGE_PREFIX) { $IMAGE_PREFIX = "" }
        $IMAGE_TAG = $env:IMAGE_TAG
        if (-not $IMAGE_TAG) { $IMAGE_TAG = "latest" }
        $VITE_API_URL = $env:VITE_API_URL
        if (-not $VITE_API_URL) { $VITE_API_URL = "http://backend-service:5000" }

        $backendImage = "${IMAGE_PREFIX}shopvibe-backend-springboot:$IMAGE_TAG"
        $frontendImage = "${IMAGE_PREFIX}shopvibe-frontend:$IMAGE_TAG"

        # Build backend (Spring Boot)
        Write-Host "Building backend image: $backendImage"
        docker build -t $backendImage backend-springboot

        # Build frontend
        Write-Host "Building frontend image: $frontendImage"
        docker build -t $frontendImage --build-arg VITE_API_URL=$VITE_API_URL ecommerce

        $push = Read-Host "Do you want to push these images to a registry? (y/n)"
        if ($push -eq "y" -or $push -eq "Y") {
            Write-Host "Pushing images..." -ForegroundColor Yellow
            docker push $backendImage
            docker push $frontendImage
        }

        Write-Host "If using a local cluster, load the images into the cluster (minikube/kind)" -ForegroundColor Yellow
        Write-Host "minikube image load $backendImage" -ForegroundColor Yellow
        Write-Host "kind load docker-image $backendImage" -ForegroundColor Yellow
    }
}

# Deploy in order
Write-Host "Deploying secrets..." -ForegroundColor Yellow
kubectl apply -f k8s\secrets.yaml

Write-Host "Deploying configmap..." -ForegroundColor Yellow
kubectl apply -f k8s\configmap.yaml

Write-Host "Deploying MySQL..." -ForegroundColor Yellow
kubectl apply -f k8s\mysql-deployment.yaml
Wait-ForDeployment "mysql-deployment"

Write-Host "Deploying backend..." -ForegroundColor Yellow
kubectl apply -f k8s\backend-deployment.yaml
Wait-ForDeployment "backend-deployment"

# If images were built/pushed and env vars exist, update deployments to use new images
if ($env:IMAGE_TAG -or $env:IMAGE_PREFIX) {
    $imagePrefix = $env:IMAGE_PREFIX
    if (-not $imagePrefix) { $imagePrefix = "" }
    $imageTag = $env:IMAGE_TAG
    if (-not $imageTag) { $imageTag = "latest" }

    $backendImage = "${imagePrefix}shopvibe-backend-springboot:$imageTag"
    kubectl set image deployment/backend-deployment backend=$backendImage --record | Out-Null
}

Write-Host "Deploying frontend..." -ForegroundColor Yellow
kubectl apply -f k8s\frontend-deployment.yaml
Wait-ForDeployment "frontend-deployment"

if ($env:IMAGE_TAG -or $env:IMAGE_PREFIX) {
    $imagePrefix = $env:IMAGE_PREFIX
    if (-not $imagePrefix) { $imagePrefix = "" }
    $imageTag = $env:IMAGE_TAG
    if (-not $imageTag) { $imageTag = "latest" }

    $frontendImage = "${imagePrefix}shopvibe-frontend:$imageTag"
    kubectl set image deployment/frontend-deployment frontend=$frontendImage --record | Out-Null
}

# Show status
Write-Host "`n✓ Deployment complete!`n" -ForegroundColor Green
Write-Host "Current status:" -ForegroundColor Yellow
kubectl get pods
Write-Host "`nServices:" -ForegroundColor Yellow
kubectl get services

# Show access information
Write-Host "`nAccess Information:" -ForegroundColor Green
Write-Host "To access the frontend, use port-forward:" -ForegroundColor Yellow
Write-Host "  kubectl port-forward service/frontend-service 8080:80" -ForegroundColor Cyan
Write-Host "  Then access at http://localhost:8080" -ForegroundColor Cyan

Write-Host "`nDeployment script completed!" -ForegroundColor Green

