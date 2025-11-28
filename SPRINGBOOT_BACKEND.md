# Spring Boot Backend for ShopVibe

This document describes the Spring Boot backend that replaces the Node.js backend.

## Overview

The Spring Boot backend provides the same REST API endpoints as the Node.js backend, ensuring compatibility with the existing React frontend.

## Project Structure

```
ecommerce/backend-springboot/
├── pom.xml                                    # Maven configuration
├── Dockerfile                                 # Docker build file
├── README.md                                  # Backend documentation
└── src/main/
    ├── java/com/shopvibe/
    │   ├── ShopVibeApplication.java          # Main application
    │   ├── config/                           # Configuration
    │   │   └── CorsConfig.java
    │   ├── controller/                       # REST controllers
    │   │   ├── AuthController.java
    │   │   ├── ProductController.java
    │   │   ├── CartController.java
    │   │   ├── OrderController.java
    │   │   └── HealthController.java
    │   ├── dto/                               # Data Transfer Objects
    │   ├── entity/                            # JPA entities
    │   │   ├── User.java
    │   │   ├── Product.java
    │   │   ├── Cart.java
    │   │   ├── CartItem.java
    │   │   ├── Order.java
    │   │   └── OrderItem.java
    │   ├── repository/                        # JPA repositories
    │   ├── security/                          # Security configuration
    │   │   ├── SecurityConfig.java
    │   │   ├── JwtAuthenticationFilter.java
    │   │   └── UserPrincipal.java
    │   └── util/                              # Utilities
    │       └── JwtUtil.java
    └── resources/
        └── application.properties             # Configuration
```

## Key Features

1. **Spring Boot 3.2.0** - Latest stable version
2. **MySQL Integration** - JPA/Hibernate with automatic schema updates
3. **JWT Authentication** - Secure token-based authentication
4. **RESTful API** - All endpoints match the Node.js backend
5. **CORS Support** - Configured for frontend integration
6. **Docker Ready** - Multi-stage Docker build
7. **Kubernetes Ready** - Compatible with existing K8s deployment

## API Compatibility

All API endpoints match the Node.js backend:

- `/api/auth/*` - Authentication endpoints
- `/api/products/*` - Product management
- `/api/cart/*` - Shopping cart operations
- `/api/orders/*` - Order management
- `/api/health` - Health check

## Building and Running

### Prerequisites
- Java 17+
- Maven 3.6+
- MySQL 8.0+

### Local Development

```bash
cd ecommerce/backend-springboot

# Build
mvn clean package

# Run
mvn spring-boot:run
```

### Docker Build

```bash
cd ecommerce/backend-springboot
docker build -t shopvibe-backend-springboot:latest .
```

### Kubernetes Deployment

The existing `k8s/backend-deployment.yaml` has been updated to use the Spring Boot image:
- Image: `shopvibe-backend-springboot:latest`
- Port: 5000 (same as Node.js backend)
- Environment variables: Same as Node.js backend

## Configuration

Environment variables (same as Node.js backend):
- `DB_HOST` - MySQL host
- `DB_PORT` - MySQL port (default: 3306)
- `DB_NAME` - Database name
- `DB_USER` - Database user
- `DB_PASSWORD` - Database password
- `JWT_SECRET` - JWT secret key
- `JWT_EXPIRE` - JWT expiration (default: 604800000 = 7 days)

## Database Schema

The Spring Boot backend uses the same MySQL schema as the Node.js backend:
- Tables are automatically created/updated via JPA `ddl-auto=update`
- Schema matches the Sequelize models from Node.js backend

## Differences from Node.js Backend

1. **Language**: Java instead of JavaScript
2. **Framework**: Spring Boot instead of Express
3. **ORM**: JPA/Hibernate instead of Sequelize
4. **Build**: Maven instead of npm
5. **Runtime**: JRE instead of Node.js

## Migration Notes

1. **No code changes needed in frontend** - API endpoints are identical
2. **Database schema compatible** - Same MySQL tables
3. **JWT tokens compatible** - Same token format and validation
4. **Response format compatible** - Same JSON structure

## Testing

The Spring Boot backend can be tested using the same API calls as the Node.js backend:

```bash
# Health check
curl http://localhost:5000/api/health

# Register user
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","password":"test123"}'

# Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test123"}'
```

## Deployment

### Update Kubernetes Deployment

The `k8s/backend-deployment.yaml` file has been updated to use the Spring Boot image. To deploy:

```bash
# Build and push image (or load to local cluster)
docker build -t shopvibe-backend-springboot:latest ecommerce/backend-springboot/

# For minikube
minikube image load shopvibe-backend-springboot:latest

# Deploy
kubectl apply -f k8s/backend-deployment.yaml
```

The frontend doesn't need any changes - it will continue to work with the Spring Boot backend.

