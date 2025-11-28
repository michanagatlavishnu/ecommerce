# Kubernetes Deployment Guide

This directory contains Kubernetes manifests for deploying the ShopVibe e-commerce application.

## Prerequisites

- Kubernetes cluster (minikube, kind, or cloud provider)
- kubectl configured to access your cluster
- Docker images built and available (or use a container registry)

## Architecture

- **Frontend**: React application served via nginx (in `ecommerce`)
- **Backend**: Spring Boot API (in `backend-springboot`)
- **Database**: MySQL 8.0

## Deployment Steps

### 1. Build Docker Images

You can build images locally (or use a CI pipeline to build & publish them).

Quick local build from project root (tags default to `latest`):

```bash
# Build backend (Spring Boot)
docker build -t shopvibe-backend-springboot:latest ./backend-springboot

# Build frontend (React/Vite)
docker build -t shopvibe-frontend:latest --build-arg VITE_API_URL=http://backend-service:5000 ./ecommerce
```

If you want to push images to a registry (Docker Hub, GitHub Container Registry, etc.), tag them with your registry/repo prefix (example uses Docker Hub user `youruser`):

```bash
docker tag shopvibe-backend-springboot:latest youruser/shopvibe-backend-springboot:latest
docker tag shopvibe-frontend:latest youruser/shopvibe-frontend:latest
docker push youruser/shopvibe-backend-springboot:latest
docker push youruser/shopvibe-frontend:latest
```

The root `k8s/deploy.sh` and `k8s/deploy.ps1` scripts accept optional env vars:

- `IMAGE_PREFIX` — registry repo prefix (e.g. `youruser/` or `ghcr.io/yourorg/`)
- `IMAGE_TAG` — image tag (defaults to `latest`)

Example setting these and running the script to build, push, and deploy (Linux/macOS bash):

```bash
export IMAGE_PREFIX=youruser/
export IMAGE_TAG=v1.0.0
cd k8s
./deploy.sh
```

NodePort / separate ports for frontend & backend
------------------------------------------------
If you prefer exposing the frontend and backend on separate external ports (NodePort) so you can access them directly using the node/minikube IP, the manifests in this repository already set the default NodePorts as follows:

- frontend -> NodePort 30080 (maps to service port 80)
- backend  -> NodePort 30050 (maps to service port 5000)

Access example (Windows cmd using minikube):

```cmd
FOR /F "tokens=*" %i IN ('minikube ip') DO set CLUSTER_IP=%i
echo Frontend -> http://%CLUSTER_IP%:30080
echo Backend  -> http://%CLUSTER_IP%:30050/api/health
```

If you're running on a cloud cluster, use the node's external IP or use LoadBalancer/Ingress instead.

Windows users (PowerShell or cmd.exe)

PowerShell (preferred on Windows 10/11):

```powershell
$env:IMAGE_PREFIX = 'youruser/'
$env:IMAGE_TAG = 'v1.0.0'
cd k8s
.\deploy.ps1
```

cmd.exe (traditional Windows prompt) — use the new `deploy.bat` wrapper:

```cmd
REM Set variables in cmd.exe
set IMAGE_PREFIX=youruser/
set IMAGE_TAG=v1.0.0
set VITE_API_URL=http://backend-service:5000

cd k8s
deploy.bat
```

Notes:
- `export` is a bash command — in cmd.exe use `set` and in PowerShell use `$env:VAR = 'value'`.
- Running `./deploy.sh` from cmd.exe fails because `.` isn't a recognized command in cmd; use Git Bash, WSL, or PowerShell instead.

### 2. Load Images to Kubernetes (if using local cluster)

For minikube:
```bash
minikube image load shopvibe-backend:latest
minikube image load shopvibe-frontend:latest
```

For kind:
```bash
kind load docker-image shopvibe-backend:latest
kind load docker-image shopvibe-frontend:latest
```

### 3. Deploy Secrets

**Important**: Update the JWT secret in `secrets.yaml` before deploying!

```bash
kubectl apply -f secrets.yaml
```

Or create secret manually:
```bash
kubectl create secret generic app-secrets \
  --from-literal=jwt-secret='your-secure-secret-key-here'
```

### 4. Deploy ConfigMap

```bash
kubectl apply -f configmap.yaml
```

### 5. Deploy MySQL

```bash
kubectl apply -f mysql-deployment.yaml
```

Wait for MySQL to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=mysql --timeout=300s
```

### 6. Deploy Backend

```bash
kubectl apply -f backend-deployment.yaml
```

### 7. Deploy Frontend

```bash
kubectl apply -f frontend-deployment.yaml
```

### 8. Verify Deployment

Check all pods are running:
```bash
kubectl get pods
```

Check services:
```bash
kubectl get services
```

### 9. Access the Application

#### Option 1: Port Forward (for testing)

```bash
# Forward frontend service
kubectl port-forward service/frontend-service 8080:80

# Access at http://localhost:8080
```

#### Option 2: LoadBalancer (if supported by your cluster)

```bash
# Get external IP
kubectl get service frontend-service

# Access via external IP
```

#### Option 3: Ingress (recommended for production)

Create an ingress resource to route traffic to your services.

## Scaling

Scale deployments:
```bash
kubectl scale deployment backend-deployment --replicas=3
kubectl scale deployment frontend-deployment --replicas=3
```

## Monitoring

View logs:
```bash
# Backend logs
kubectl logs -f deployment/backend-deployment

# Frontend logs
kubectl logs -f deployment/frontend-deployment

# MySQL logs
kubectl logs -f deployment/mysql-deployment
```

## Troubleshooting

### Check pod status
```bash
kubectl describe pod <pod-name>
```

### Check events
```bash
kubectl get events --sort-by='.lastTimestamp'
```

### Debug a pod
```bash
kubectl exec -it <pod-name> -- /bin/sh
```

## Production Considerations

1. **Use a container registry** instead of loading images locally
2. **Update imagePullPolicy** to `Always` in production
3. **Use proper secrets management** (e.g., Sealed Secrets, External Secrets Operator)
4. **Set up Ingress** with TLS certificates
5. **Configure resource limits** appropriately
6. **Set up monitoring and logging** (Prometheus, Grafana, ELK stack)
7. **Use StatefulSet for MySQL** in production with proper backups
8. **Configure network policies** for security
9. **Set up horizontal pod autoscaling** (HPA)
10. **Use persistent volumes** with proper storage classes

## Cleanup

To remove all resources:
```bash
kubectl delete -f frontend-deployment.yaml
kubectl delete -f backend-deployment.yaml
kubectl delete -f mysql-deployment.yaml
kubectl delete -f configmap.yaml
kubectl delete -f secrets.yaml
```

