# Event Booking Application | Spring Boot Microservices & AWS EKS

A cloud-native Event Booking Application developed using Spring Boot Microservices, Apache Kafka, MySQL, Docker, Kubernetes, and AWS.

This project demonstrates the development, containerization, and deployment of a distributed microservices application on Amazon Elastic Kubernetes Service (EKS).

## 1. Project Overview

The application consists of eight Spring Boot microservices and uses Apache Kafka for asynchronous communication between Booking and Payment services.

### Microservices

| Service | Responsibility |
|---|---|
| API Gateway | Routes client requests to microservices |
| Config Server | Centralized configuration management |
| Eureka Server | Service discovery |
| User Service | User management |
| Event Service | Event management |
| Seat Service | Seat availability and management |
| Booking Service | Event booking operations |
| Payment Service | Payment processing |

### Architecture

```text
                    CLIENT
                       |
                  API GATEWAY
                       |
       +---------------+---------------+
       |               |               |
   USER SERVICE   EVENT SERVICE   SEAT SERVICE
       |               |               |
       +---------------+---------------+
                       |
                 BOOKING SERVICE
                       |
                 APACHE KAFKA
                       |
                 PAYMENT SERVICE
                       |
                 MYSQL DATABASE
                       |
                  AWS RDS
```

**Supporting components:**
- Config Server – Centralized configuration.
- Eureka Server – Service registration and discovery.
- Apache Kafka – Asynchronous communication between Booking and Payment services.
- Amazon RDS – MySQL database hosting for application services.

## 2. Technologies Used

| Category | Technologies |
|---|---|
| Backend | Java, Spring Boot |
| Architecture | Microservices, Spring Cloud |
| API Gateway | Spring Cloud Gateway |
| Service Discovery | Netflix Eureka |
| Configuration | Spring Cloud Config |
| Messaging | Apache Kafka |
| Database | MySQL, Amazon RDS |
| Build Tool | Maven |
| Containerization | Docker, Docker Compose |
| Container Registry | Amazon ECR |
| Cloud Platform | AWS |
| Kubernetes | Amazon EKS |
| Load Balancing | AWS Application Load Balancer |
| Testing | Postman |
| Version Control | Git, GitHub |

## 3. Application Development

- Developed independent Spring Boot microservices.
- Implemented REST APIs for communication between services.
- Configured API Gateway for centralized request routing.
- Integrated Eureka Server for service registration and discovery.
- Configured Spring Cloud Config Server for centralized configuration.
- Implemented Kafka-based asynchronous communication between Booking and Payment services.
- Integrated MySQL databases hosted on Amazon RDS.
- Tested APIs using Postman.

## 4. Docker Containerization

Each microservice was containerized using Docker.

**Steps performed:**

1. Created Dockerfiles for individual microservices.
2. Built executable JAR files using Maven.
3. Created Docker images.
4. Configured multi-container deployment using Docker Compose.
5. Tested application containers.

Example commands:

```bash
# Build Spring Boot application
mvn clean package -DskipTests

# Build Docker image
docker build -t user-service:latest .

# Run Docker container
docker run -d -p 9000:9000 user-service:latest

# Check running containers
docker ps

# View Docker images
docker images
```

## 5. GitHub Source Code

The project source code is hosted on GitHub.

```bash
# Clone repository
git clone <YOUR_GITHUB_REPOSITORY_URL>

# Navigate to project
cd <PROJECT_DIRECTORY>

# Check project files
ls
```

## 6. AWS Infrastructure Setup

### Step 1: Create EC2 Administration Instance

Created an EC2 instance with the following configuration:

| Configuration | Value |
|---|---|
| Operating System | Ubuntu |
| Instance Type | c7i-flex.large |
| Purpose | EKS administration machine |
| Tools | AWS CLI, kubectl, Docker, eksctl |

The EC2 instance is used to manage the EKS cluster and execute deployment commands.

**Install required tools:**

- AWS CLI
- kubectl
- eksctl
- Docker

Configure AWS credentials and permissions using an appropriate IAM role.

### Step 2: Create Amazon EKS Cluster

Created an Amazon EKS cluster in the ap-south-1 region.

The EKS control plane is managed by AWS.

Example cluster creation:

```bash
eksctl create cluster \
  --name ticket-booking-cluster \
  --region ap-south-1 \
  --version <SUPPORTED_KUBERNETES_VERSION> \
  --without-nodegroup
```

### Step 3: Create Worker Node Group

Created a managed node group with the following scaling configuration:

| Configuration | Value |
|---|---|
| Node Group | ticket-workers |
| Minimum Nodes | 1 |
| Desired Nodes | 1 |
| Maximum Nodes | 2 |
| Instance Type | Selected worker instance type |

Example:

```bash
eksctl create nodegroup \
  --cluster ticket-booking-cluster \
  --region ap-south-1 \
  --name ticket-workers \
  --node-type t3.small \
  --nodes 1 \
  --nodes-min 1 \
  --nodes-max 2
```

The worker nodes run the application pods.

### Step 4: Connect to EKS Cluster

```bash
aws eks update-kubeconfig \
  --region ap-south-1 \
  --name ticket-booking-cluster

# Verify cluster connection
kubectl get nodes

# Check cluster information
kubectl cluster-info
```

## 7. Amazon ECR – Docker Image Registry

Created individual ECR repositories for each microservice.

Example repository names:

```text
config-server
eureka-server
api-gateway
user-service
event-service
seat-service
booking-service
payment-service
```

**Build and push images:**

```bash
# Authenticate Docker with ECR
aws ecr get-login-password --region ap-south-1 |
docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com

# Build image
docker build -t user-service:latest .

# Tag image
docker tag user-service:latest \
<AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/user-service:latest

# Push image
docker push \
<AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/user-service:latest
```

Repeat the process for all microservices.

## 8. Kubernetes Deployment and Service Configuration

Created individual Kubernetes Deployment and Service YAML files for all microservices.

### Suggested Kubernetes Directory Structure

```text
Kubernetes/
│
├── namespace.yaml
│
├── config-server-deployment.yaml
├── config-server-service.yaml
│
├── eureka-server-deployment.yaml
├── eureka-server-service.yaml
│
├── api-gateway-deployment.yaml
├── api-gateway-service.yaml
│
├── user-service-deployment.yaml
├── user-service-service.yaml
│
├── event-service-deployment.yaml
├── event-service-service.yaml
│
├── seat-service-deployment.yaml
├── seat-service-service.yaml
│
├── booking-service-deployment.yaml
├── booking-service-service.yaml
│
├── payment-service-deployment.yaml
├── payment-service-service.yaml
│
├── kafka-deployment.yaml
├── kafka-service.yaml
│
└── booking-ingress.yaml
```

### Deployment YAML

Each microservice has its own Kubernetes Deployment configuration.

Deployment manages:
- Docker image selection from Amazon ECR.
- Number of replicas.
- Environment variables.
- Container ports.
- Pod creation and replacement.
- Restart and recovery.

### Service YAML

Created Kubernetes ClusterIP Services for internal communication between microservices.

Each service provides:
- Stable internal DNS.
- Service discovery within the Kubernetes namespace.
- Communication between application pods.

### Deploy Kubernetes Resources

```bash
# Create namespace
kubectl apply -f namespace.yaml

# Deploy Config Server
kubectl apply -f config-server-deployment.yaml
kubectl apply -f config-server-service.yaml

# Deploy Eureka Server
kubectl apply -f eureka-server-deployment.yaml
kubectl apply -f eureka-server-service.yaml

# Deploy API Gateway
kubectl apply -f api-gateway-deployment.yaml
kubectl apply -f api-gateway-service.yaml

# Deploy application microservices
kubectl apply -f user-service-deployment.yaml
kubectl apply -f user-service-service.yaml

kubectl apply -f event-service-deployment.yaml
kubectl apply -f event-service-service.yaml

kubectl apply -f seat-service-deployment.yaml
kubectl apply -f seat-service-service.yaml

kubectl apply -f booking-service-deployment.yaml
kubectl apply -f booking-service-service.yaml

kubectl apply -f payment-service-deployment.yaml
kubectl apply -f payment-service-service.yaml

# Deploy Kafka
kubectl apply -f kafka-deployment.yaml
kubectl apply -f kafka-service.yaml
```

*Apply the actual manifests in dependency order and ensure the image names, ports, namespace, secrets, and environment variables match your application.*

## 9. AWS Application Load Balancer – Ingress

Configured AWS Load Balancer Controller and Kubernetes ALB Ingress.

The ALB provides external access to the API Gateway.

**Ingress configuration:**
- Internet-facing Application Load Balancer.
- Target type: IP.
- Ingress class: ALB.
- Backend: API Gateway Kubernetes Service.
- Backend port: 8222.

Example:

```bash
# Deploy ALB Ingress
kubectl apply -f booking-ingress.yaml

# Check ingress
kubectl get ingress -n booking

# Describe ingress
kubectl describe ingress booking-ingress -n booking

# Get ALB DNS
kubectl get ingress -n booking
```

## 10. Application Testing

Used Postman to test application APIs through the ALB DNS endpoint.

Example:

```text
http://<ALB-DNS>/api/users
http://<ALB-DNS>/api/events
http://<ALB-DNS>/api/bookings
```

Validated:
- API Gateway routing.
- Microservice communication.
- User and event operations.
- Seat availability.
- Booking workflow.
- Kafka communication between Booking and Payment services.
- Database connectivity with Amazon RDS.

## 11. Kubernetes Monitoring and Troubleshooting

Useful commands:

```bash
# Check nodes
kubectl get nodes

# Check all pods
kubectl get pods -n booking -o wide

# Check deployments
kubectl get deployments -n booking

# Check services
kubectl get services -n booking

# Check endpoints
kubectl get endpoints -n booking

# View pod logs
kubectl logs <POD_NAME> -n booking

# Describe pod
kubectl describe pod <POD_NAME> -n booking

# Follow application logs
kubectl logs -f <POD_NAME> -n booking

# Check ingress
kubectl get ingress -n booking
```

## 12. Project Highlights

- Developed an end-to-end Spring Boot microservices application.
- Implemented service discovery and centralized configuration.
- Integrated Kafka for asynchronous Booking and Payment communication.
- Used Amazon RDS for centralized MySQL database hosting.
- Containerized all microservices using Docker.
- Stored container images in Amazon ECR.
- Deployed microservices on Amazon EKS.
- Configured worker node group autoscaling boundaries from 1 to 2 nodes.
- Exposed the application using AWS Application Load Balancer and Kubernetes Ingress.
- Tested APIs through Postman using the ALB DNS endpoint.

## 13. Learning Outcomes

This project provided practical experience in:

- Java backend development.
- Spring Boot Microservices architecture.
- Kafka-based asynchronous communication.
- Docker containerization.
- AWS cloud infrastructure.
- Kubernetes deployments and services.
- Amazon EKS cluster management.
- Amazon ECR image management.
- AWS RDS database connectivity.
- ALB Ingress configuration.
- Cloud-native application deployment and troubleshooting.

---
# Event Booking Application | Spring Boot Microservices & AWS

<p align="center">
  <img src="aws_eks_ticket.png"
       alt="Event Booking Microservices Architecture"
       width="100%">
</p>
=
---
## Author

**Manjula G**

GitHub: https://github.com/MNAJULAG7

LinkedIn: https://www.linkedin.com/in/manjula-g/

**Project:** Event Booking Application – Spring Boot Microservices & AWS EKS
