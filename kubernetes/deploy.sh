#!/bin/bash

# Complete Kubernetes Deployment Guide for MERN E-Commerce App
# This script automates the deployment process on minikube

set -e

echo "=========================================="
echo "Kubernetes Deployment Script"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Verify minikube is running
echo -e "${YELLOW}Step 1: Checking minikube status...${NC}"
if ! command -v minikube &> /dev/null; then
    echo -e "${RED}minikube not found! Please install minikube first.${NC}"
    exit 1
fi

if ! minikube status | grep -q "running"; then
    echo -e "${YELLOW}Starting minikube...${NC}"
    minikube start --driver=docker
else
    echo -e "${GREEN}minikube is already running${NC}"
fi

# Step 2: Configure Docker to use minikube's Docker daemon
echo -e "${YELLOW}Step 2: Configuring Docker for minikube...${NC}"
eval $(minikube docker-env)
echo -e "${GREEN}Docker environment configured${NC}"

# Step 3: Build Docker images
echo -e "${YELLOW}Step 3: Building Docker images...${NC}"
echo -e "${YELLOW}Building backend image...${NC}"
cd ../server
docker build -t backend:latest .
cd ../

echo -e "${YELLOW}Building frontend image...${NC}"
cd my-project
docker build -t frontend:latest .
cd ../

echo -e "${GREEN}Docker images built successfully!${NC}"

# Step 4: Apply Kubernetes manifests
echo -e "${YELLOW}Step 4: Applying Kubernetes manifests...${NC}"
kubectl apply -f kubernetes/01-mongodb-pvc.yaml
echo -e "${GREEN}✓ MongoDB PVC created${NC}"

kubectl apply -f kubernetes/02-mongodb-deployment.yaml
echo -e "${GREEN}✓ MongoDB Deployment created${NC}"

kubectl apply -f kubernetes/03-mongodb-service.yaml
echo -e "${GREEN}✓ MongoDB Service created${NC}"

kubectl apply -f kubernetes/04-backend-deployment.yaml
echo -e "${GREEN}✓ Backend Deployment created${NC}"

kubectl apply -f kubernetes/05-backend-service.yaml
echo -e "${GREEN}✓ Backend Service created${NC}"

kubectl apply -f kubernetes/06-frontend-deployment.yaml
echo -e "${GREEN}✓ Frontend Deployment created${NC}"

kubectl apply -f kubernetes/07-frontend-service.yaml
echo -e "${GREEN}✓ Frontend Service created${NC}"

kubectl apply -f kubernetes/08-backend-hpa.yaml
echo -e "${GREEN}✓ Backend HPA created${NC}"

kubectl apply -f kubernetes/09-frontend-hpa.yaml
echo -e "${GREEN}✓ Frontend HPA created${NC}"

# Step 5: Wait for pods to be ready
echo -e "${YELLOW}Step 5: Waiting for pods to be ready...${NC}"
sleep 10
kubectl wait --for=condition=ready pod -l app=mongodb --timeout=300s
echo -e "${GREEN}✓ MongoDB pod is ready${NC}"

sleep 5
kubectl wait --for=condition=ready pod -l app=backend --timeout=300s
echo -e "${GREEN}✓ Backend pods are ready${NC}"

sleep 5
kubectl wait --for=condition=ready pod -l app=frontend --timeout=300s
echo -e "${GREEN}✓ Frontend pods are ready${NC}"

# Step 6: Get service URLs
echo -e "${YELLOW}Step 6: Getting service information...${NC}"
MINIKUBE_IP=$(minikube ip)
echo ""
echo -e "${GREEN}=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo "Minikube IP: ${MINIKUBE_IP}"
echo ""
echo "Access your services:"
echo -e "Frontend:  http://${MINIKUBE_IP}:30000"
echo -e "Backend:   http://${MINIKUBE_IP}:30001"
echo -e "MongoDB:   ${MINIKUBE_IP}:30017"
echo ""
echo -e "View Kubernetes Dashboard:"
echo -e "minikube dashboard"
echo "=========================================="
echo ""

echo -e "${YELLOW}Checking pod status...${NC}"
kubectl get pods -o wide

echo -e "${YELLOW}Checking service status...${NC}"
kubectl get svc
