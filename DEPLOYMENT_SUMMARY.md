# Kubernetes Deployment Summary

This document summarizes the Kubernetes deployment setup for the ShopVibe e-commerce application.

## 📁 Files Created

### Dockerfiles
- `ecommerce/backend/Dockerfile` - Backend Node.js application
- `ecommerce/Dockerfile` - Frontend React application (multi-stage build with nginx)
- `ecommerce/nginx.conf` - Nginx configuration for serving the React app
- `.dockerignore` files for both frontend and backend

### Kubernetes Manifests
- `k8s/backend-deployment.yaml` - Backend deployment and service
- `k8s/frontend-deployment.yaml` - Frontend deployment and service
- `k8s/mysql-deployment.yaml` - MySQL deployment, service, and PVC
- `k8s/configmap.yaml` - Configuration for non-sensitive data
- `k8s/secrets.yaml` - Secrets for sensitive data (JWT secret)
- `k8s/ingress.yaml` - Optional ingress configuration
- `k8s/kustomization.yaml` - Kustomize configuration

### Deployment Scripts
- `k8s/deploy.sh` - Bash deployment script (Linux/Mac)
- `k8s/deploy.ps1` - PowerShell deployment script (Windows)

### Documentation
- `k8s/README.md` - Comprehensive deployment guide
- `k8s/QUICKSTART.md` - Quick start guide

### Frontend Configuration
- `ecommerce/src/config/api.js` - API client configuration
- Updated `ecommerce/vite.config.js` - Vite configuration with proxy

## 🏗️ Architecture

```
┌─────────────────┐
│   Frontend      │
│   (React)       │
│   Port: 80      │
└────────┬────────┘
         │
         │ HTTP
         │
┌────────▼────────┐
│   Backend       │
│   (Node.js)     │
│   Port: 5000    │
└────────┬────────┘
         │
         │ MySQL
         │
┌────────▼────────┐
│   MySQL         │
│   Port: 3306    │
└─────────────────┘
```

## 🚀 Quick Start

### Prerequisites
- Kubernetes cluster (minikube, kind, or cloud provider)
- kubectl configured
- Docker (for building images)

### Deployment Steps

1. **Build Docker Images**
   ```bash
   # Backend
   cd ecommerce/backend
   docker build -t shopvibe-backend:latest .
   
   # Frontend
   cd ../..
   cd ecommerce
   docker build -t shopvibe-frontend:latest --build-arg VITE_API_URL=http://backend-service:5000 .
   ```

2. **Load Images to Cluster** (for local clusters)
   ```bash
   # Minikube
   minikube image load shopvibe-backend:latest
   minikube image load shopvibe-frontend:latest
   
   # Kind
   kind load docker-image shopvibe-backend:latest
   kind load docker-image shopvibe-frontend:latest
   ```

3. **Deploy to Kubernetes**
   ```bash
   # Using script (recommended)
   ./k8s/deploy.sh  # Linux/Mac
   # or
   .\k8s\deploy.ps1  # Windows PowerShell
   
   # Or manually
   kubectl apply -f k8s/secrets.yaml
   kubectl apply -f k8s/configmap.yaml
   kubectl apply -f k8s/mysql-deployment.yaml
   kubectl apply -f k8s/backend-deployment.yaml
   kubectl apply -f k8s/frontend-deployment.yaml
   ```

4. **Access the Application**
   ```bash
   kubectl port-forward service/frontend-service 8080:80
   # Open http://localhost:8080
   ```

## 📊 Resource Configuration

### Backend
- Replicas: 2
- CPU: 250m request, 500m limit
- Memory: 256Mi request, 512Mi limit
- Health checks: /api/health endpoint

### Frontend
- Replicas: 2
- CPU: 100m request, 200m limit
- Memory: 128Mi request, 256Mi limit
- Health checks: /health endpoint

### MySQL
- Replicas: 1
- CPU: 250m request, 500m limit
- Memory: 512Mi request, 1Gi limit
- Storage: 10Gi PVC

## 🔧 Configuration

### Environment Variables

**Backend** (from ConfigMap/Secrets):
- `PORT`: 5000
- `DB_HOST`: mysql-service
- `DB_PORT`: 3306
- `DB_NAME`: shopvibe
- `DB_USER`: shopvibe
- `DB_PASSWORD`: From mysql-secret
- `JWT_SECRET`: From secrets
- `JWT_EXPIRE`: 7d

**Frontend**:
- `VITE_API_URL`: http://backend-service:5000 (set at build time)

### Services

- **frontend-service**: LoadBalancer, port 80
- **backend-service**: ClusterIP, port 5000
- **mysql-service**: ClusterIP, port 3306

## 🔒 Security Notes

1. **Secrets**: Update `k8s/secrets.yaml` with a strong JWT secret before deploying
2. **Production**: Use proper secrets management (Sealed Secrets, External Secrets)
3. **TLS**: Configure ingress with TLS certificates for production
4. **Network Policies**: Consider adding network policies for pod-to-pod communication

## 📈 Scaling

```bash
# Scale backend
kubectl scale deployment backend-deployment --replicas=3

# Scale frontend
kubectl scale deployment frontend-deployment --replicas=3
```

## 🔍 Monitoring

```bash
# View logs
kubectl logs -f deployment/backend-deployment
kubectl logs -f deployment/frontend-deployment

# Check pod status
kubectl get pods

# Describe resources
kubectl describe deployment backend-deployment
```

## 🧹 Cleanup

```bash
kubectl delete -f k8s/
```

## 📝 Next Steps for Production

1. Set up a container registry (Docker Hub, GCR, ECR, etc.)
2. Update imagePullPolicy to `Always`
3. Configure Ingress with TLS
4. Set up monitoring (Prometheus, Grafana)
5. Configure horizontal pod autoscaling (HPA)
6. Set up database backups
7. Use StatefulSet for MySQL in production
8. Configure network policies
9. Set up CI/CD pipeline
10. Use proper secrets management

## 🐛 Troubleshooting

See `k8s/README.md` and `k8s/QUICKSTART.md` for detailed troubleshooting guides.

Common issues:
- Pods not starting: Check logs and describe pod
- Backend can't connect to MySQL: Verify MySQL service is running
- Frontend can't connect to backend: Check service names and ports
- Images not found: Ensure images are loaded/pushed to registry

