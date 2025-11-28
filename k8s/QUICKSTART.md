# Quick Start Guide - Kubernetes Deployment

## Prerequisites

- Kubernetes cluster (minikube, kind, or cloud provider)
- kubectl installed and configured
- Docker installed (for building images)

## Quick Deployment

### Option 1: Using the Deployment Script (Recommended)

```bash
# Make script executable (Linux/Mac)
chmod +x k8s/deploy.sh

# Run deployment script
./k8s/deploy.sh
```

### Option 2: Manual Deployment

```bash
# 1. Build and load images (for local clusters)
cd ecommerce/backend
docker build -t shopvibe-backend:latest .
cd ../..
cd ecommerce
docker build -t shopvibe-frontend:latest --build-arg VITE_API_URL=http://backend-service:5000 .
cd ..

# For minikube:
minikube image load shopvibe-backend:latest
minikube image load shopvibe-frontend:latest

# For kind:
kind load docker-image shopvibe-backend:latest
kind load docker-image shopvibe-frontend:latest

# 2. Deploy all resources
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml

# 3. Wait for deployments
kubectl wait --for=condition=available --timeout=300s deployment/mysql-deployment
kubectl wait --for=condition=available --timeout=300s deployment/backend-deployment
kubectl wait --for=condition=available --timeout=300s deployment/frontend-deployment

# 4. Check status
kubectl get pods
kubectl get services
```

## Access the Application

### Port Forward (Easiest for Testing)

```bash
kubectl port-forward service/frontend-service 8080:80
```

Then open http://localhost:8080 in your browser.

### Using LoadBalancer

If your cluster supports LoadBalancer:

```bash
# Get external IP
kubectl get service frontend-service

# Access via the external IP shown
```

### Using Ingress

If you have an ingress controller installed:

```bash
kubectl apply -f k8s/ingress.yaml

# Update /etc/hosts (or C:\Windows\System32\drivers\etc\hosts on Windows)
# Add: <ingress-ip> shopvibe.local

# Access at http://shopvibe.local
```

## Verify Deployment

```bash
# Check all pods are running
kubectl get pods

# Check services
kubectl get services

# View logs
kubectl logs -f deployment/backend-deployment
kubectl logs -f deployment/frontend-deployment
```

## Troubleshooting

### Pods not starting

```bash
# Describe pod to see events
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

### Backend can't connect to MySQL

```bash
# Check MySQL is running
kubectl get pods -l app=mysql

# Check MySQL service
kubectl get service mysql-service

# Test connection from backend pod
kubectl exec -it <backend-pod-name> -- sh
# Inside pod: ping mysql-service
```

### Frontend can't connect to backend

```bash
# Check backend service
kubectl get service backend-service

# Test from frontend pod
kubectl exec -it <frontend-pod-name> -- sh
# Inside pod: wget -O- http://backend-service:5000/api/health
```

## Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/frontend-deployment.yaml
kubectl delete -f k8s/backend-deployment.yaml
kubectl delete -f k8s/mysql-deployment.yaml
kubectl delete -f k8s/configmap.yaml
kubectl delete -f k8s/secrets.yaml

# Or delete everything at once
kubectl delete -f k8s/
```

## Next Steps

- Set up monitoring (Prometheus, Grafana)
- Configure Ingress with TLS
- Set up CI/CD pipeline
- Configure horizontal pod autoscaling
- Set up database backups

