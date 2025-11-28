#!/bin/bash

# Kubernetes Deployment Script for ShopVibe
# This script helps deploy the application to Kubernetes

set -e

echo "🚀 Starting ShopVibe Kubernetes Deployment..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed or not in PATH${NC}"
    exit 1
fi

# Check if docker is available (for building images)
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW}Warning: docker is not installed. You'll need to build images separately.${NC}"
fi

# Function to check if a resource exists
check_resource() {
    kubectl get $1 $2 &> /dev/null
}

# Function to wait for deployment
wait_for_deployment() {
    local deployment=$1
    echo -e "${YELLOW}Waiting for $deployment to be ready...${NC}"
    kubectl wait --for=condition=available --timeout=300s deployment/$deployment || {
        echo -e "${RED}Deployment $deployment failed to become ready${NC}"
        kubectl describe deployment $deployment
        exit 1
    }
    echo -e "${GREEN}✓ $deployment is ready${NC}"
}

# Build images (optional, can be skipped if images are already built)
if command -v docker &> /dev/null; then
    read -p "Do you want to build Docker images? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Building Docker images...${NC}"

        # allow env variables IMAGE_PREFIX and IMAGE_TAG
        IMAGE_PREFIX=${IMAGE_PREFIX:-}
        IMAGE_TAG=${IMAGE_TAG:-latest}
        VITE_API_URL=${VITE_API_URL:-http://backend-service:5000}

        BACKEND_IMAGE="${IMAGE_PREFIX}shopvibe-backend-springboot:${IMAGE_TAG}"
        FRONTEND_IMAGE="${IMAGE_PREFIX}shopvibe-frontend:${IMAGE_TAG}"

        # Build backend (Spring Boot) from backend-springboot
        echo "Building backend image ($BACKEND_IMAGE)..."
        docker build -t $BACKEND_IMAGE backend-springboot

        # Build frontend from ecommerce
        echo "Building frontend image ($FRONTEND_IMAGE)..."
        docker build -t $FRONTEND_IMAGE --build-arg VITE_API_URL=$VITE_API_URL ecommerce

        # Push images if user wants
        read -p "Do you want to push these images to a registry? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}Pushing images to registry...${NC}"
            docker push $BACKEND_IMAGE
            docker push $FRONTEND_IMAGE
        fi

        # Load images to cluster (for local clusters like minikube/kind)
        if kubectl config current-context | grep -q "minikube\|kind"; then
            echo -e "${YELLOW}Loading images to cluster...${NC}"
            if kubectl config current-context | grep -q "minikube"; then
                minikube image load $BACKEND_IMAGE
                minikube image load $FRONTEND_IMAGE
            elif kubectl config current-context | grep -q "kind"; then
                kind load docker-image $BACKEND_IMAGE
                kind load docker-image $FRONTEND_IMAGE
            fi
        fi
    fi
fi

# Deploy in order
echo -e "${YELLOW}Deploying secrets...${NC}"
kubectl apply -f k8s/secrets.yaml

echo -e "${YELLOW}Deploying configmap...${NC}"
kubectl apply -f k8s/configmap.yaml

echo -e "${YELLOW}Deploying MySQL...${NC}"
kubectl apply -f k8s/mysql-deployment.yaml
wait_for_deployment mysql-deployment

echo -e "${YELLOW}Deploying backend...${NC}"
kubectl apply -f k8s/backend-deployment.yaml
wait_for_deployment backend-deployment

# If images were built/pushed and an IMAGE_PREFIX/IMAGE_TAG is set, update deployments to use new images
if [[ -n "$IMAGE_TAG" || -n "$IMAGE_PREFIX" ]]; then
    BACKEND_IMAGE=${IMAGE_PREFIX:-}${BACKEND_IMAGE:-shopvibe-backend-springboot:latest}
    kubectl set image deployment/backend-deployment backend=${BACKEND_IMAGE} --record || true
fi

echo -e "${YELLOW}Deploying frontend...${NC}"
kubectl apply -f k8s/frontend-deployment.yaml
wait_for_deployment frontend-deployment

if [[ -n "$IMAGE_TAG" || -n "$IMAGE_PREFIX" ]]; then
    FRONTEND_IMAGE=${IMAGE_PREFIX:-}${FRONTEND_IMAGE:-shopvibe-frontend:latest}
    kubectl set image deployment/frontend-deployment frontend=${FRONTEND_IMAGE} --record || true
fi

# Show status
echo -e "\n${GREEN}✓ Deployment complete!${NC}\n"
echo -e "${YELLOW}Current status:${NC}"
kubectl get pods
echo -e "\n${YELLOW}Services:${NC}"
kubectl get services

# Show access information
echo -e "\n${GREEN}Access Information:${NC}"
FRONTEND_SERVICE=$(kubectl get service frontend-service -o jsonpath='{.spec.type}')
if [ "$FRONTEND_SERVICE" = "LoadBalancer" ]; then
    EXTERNAL_IP=$(kubectl get service frontend-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    if [ -z "$EXTERNAL_IP" ]; then
        echo "LoadBalancer IP is pending. Use port-forward:"
        echo "  kubectl port-forward service/frontend-service 8080:80"
        echo "  Then access at http://localhost:8080"
    else
        echo "Frontend available at: http://$EXTERNAL_IP"
    fi
else
    echo "To access the frontend, use port-forward:"
    echo "  kubectl port-forward service/frontend-service 8080:80"
    echo "  Then access at http://localhost:8080"
fi

echo -e "\n${GREEN}Deployment script completed!${NC}"

