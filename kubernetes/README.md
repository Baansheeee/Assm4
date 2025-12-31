# Comprehensive Kubernetes Deployment Guide for MERN E-Commerce Application

## 📋 Overview

This guide walks you through deploying a complete MERN (MongoDB, Express, React, Node.js) e-commerce application on minikube with Kubernetes orchestration, persistent storage, and auto-scaling.

## 📁 Directory Structure

```
kubernetes/
├── 01-mongodb-pvc.yaml          # MongoDB Persistent Volume Claim
├── 02-mongodb-deployment.yaml   # MongoDB Deployment
├── 03-mongodb-service.yaml      # MongoDB Service (NodePort)
├── 04-backend-deployment.yaml   # Backend Deployment with 2+ replicas
├── 05-backend-service.yaml      # Backend Service (NodePort)
├── 06-frontend-deployment.yaml  # Frontend Deployment with 2+ replicas
├── 07-frontend-service.yaml     # Frontend Service (NodePort)
├── 08-backend-hpa.yaml          # Backend HorizontalPodAutoscaler
└── 09-frontend-hpa.yaml         # Frontend HorizontalPodAutoscaler
```

## 🚀 Step-by-Step Deployment Guide

### Prerequisites

- minikube installed locally with Docker driver
- Docker Desktop installed
- kubectl installed
- Node.js and npm installed

### Step 1: Start minikube with Docker Driver

```bash
minikube start --driver=docker
```

**Output should show:**
```
✅ minikube v1.x.x on Windows
🎯 Using the docker driver based on user configuration
🐳 Pulling base image ...
💾 Downloading Kubernetes v1.xx.x ...
🎉 Successfully started minikube!
```

### Step 2: Configure Docker to Use minikube's Docker Daemon

This ensures Docker images are built inside minikube, avoiding the need for a registry.

```bash
# For PowerShell on Windows:
minikube docker-env | Invoke-Expression

# For Bash/Linux/Mac:
eval $(minikube docker-env)
```

**Verify it worked:**
```bash
docker ps  # Should show minikube containers
```

### Step 3: Build Docker Images

#### Build Backend Image

```bash
cd server
docker build -t backend:latest .
cd ..
```

**Dockerfile used (server/Dockerfile):**
- Multi-stage build with node:20-alpine
- Installs dependencies with npm install
- Health checks with HTTP probes
- Exposes port 3001

#### Build Frontend Image

```bash
cd my-project
docker build -t frontend:latest .
cd ..
```

**Dockerfile used (my-project/Dockerfile):**
- Multi-stage build (builder → serve)
- Builds React app with Vite
- Uses serve to run on port 3000
- Node Options for memory management

### Step 4: Apply Kubernetes Manifests

Navigate to the kubernetes directory and apply YAML files in order:

```bash
cd kubernetes

# 1. Create MongoDB storage
kubectl apply -f 01-mongodb-pvc.yaml

# 2. Deploy MongoDB
kubectl apply -f 02-mongodb-deployment.yaml

# 3. Expose MongoDB
kubectl apply -f 03-mongodb-service.yaml

# 4. Deploy Backend
kubectl apply -f 04-backend-deployment.yaml

# 5. Expose Backend
kubectl apply -f 05-backend-service.yaml

# 6. Deploy Frontend
kubectl apply -f 06-frontend-deployment.yaml

# 7. Expose Frontend
kubectl apply -f 07-frontend-service.yaml

# 8. Setup Backend Auto-scaling
kubectl apply -f 08-backend-hpa.yaml

# 9. Setup Frontend Auto-scaling
kubectl apply -f 09-frontend-hpa.yaml
```

**Or use a single command:**
```bash
kubectl apply -f .
```

### Step 5: Verify Deployment

#### Check Pod Status

```bash
kubectl get pods
```

Expected output:
```
NAME                        READY   STATUS    RESTARTS   AGE
mongodb-xxxxx              1/1     Running   0          2m
backend-xxxxx              1/1     Running   0          1m
backend-xxxxx              1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
```

#### Check Services

```bash
kubectl get svc
```

Expected output:
```
NAME                TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)
kubernetes          ClusterIP  10.96.0.1       <none>        443/TCP
mongodb-service     NodePort   10.96.xxx.xxx   <none>        27017:30017/TCP
backend-service     NodePort   10.96.xxx.xxx   <none>        3001:30001/TCP
frontend-service    NodePort   10.96.xxx.xxx   <none>        3000:30000/TCP
```

#### Check HPA Status

```bash
kubectl get hpa
```

Expected output:
```
NAME             REFERENCE            TARGETS             MINPODS   MAXPODS   REPLICAS   AGE
backend-hpa      Deployment/backend   30%/70%, 40%/80%    2         5         2          2m
frontend-hpa     Deployment/frontend  25%/70%, 35%/80%    2         5         2          2m
```

### Step 6: Access Your Application

Get minikube IP:
```bash
minikube ip
```

**Access URLs** (replace `<MINIKUBE_IP>` with actual IP):
- **Frontend:** `http://<MINIKUBE_IP>:30000`
- **Backend API:** `http://<MINIKUBE_IP>:30001`
- **MongoDB:** `<MINIKUBE_IP>:30017`

### Step 7: View Logs and Debug

#### View Pod Logs

```bash
# Backend logs
kubectl logs -f deployment/backend

# Frontend logs
kubectl logs -f deployment/frontend

# MongoDB logs
kubectl logs -f deployment/mongodb
```

#### Describe Pod Details

```bash
kubectl describe pod <pod-name>
```

#### Execute Commands in Pod

```bash
# Connect to backend pod
kubectl exec -it <backend-pod-name> -- sh

# Connect to MongoDB
kubectl exec -it <mongodb-pod-name> -- mongosh
```

### Step 8: Dashboard Access

View the Kubernetes Dashboard:

```bash
minikube dashboard
```

This opens a browser with full cluster visibility including:
- Pod status and logs
- Resource usage
- Deployment information
- HPA scaling metrics

## 📊 Understanding the YAML Files

### MongoDB PVC (01-mongodb-pvc.yaml)
- **Purpose:** Create persistent storage for database
- **Size:** 5Gi
- **Access Mode:** ReadWriteOnce (single pod access)

### MongoDB Deployment (02-mongodb-deployment.yaml)
- **Replicas:** 1 (database should be single instance)
- **Image:** mongo:7.0
- **Port:** 27017
- **Health Checks:** Liveness and Readiness probes
- **Storage:** Mounted to /data/db using PVC

### Backend Deployment (04-backend-deployment.yaml)
- **Replicas:** 2 (initial)
- **Image:** backend:latest
- **Port:** 3001
- **Env Variables:** MongoDB URI, JWT secret, Admin credentials
- **Health Checks:** HTTP probes on port 3001
- **Resources:** Requests (128Mi mem, 100m CPU), Limits (256Mi mem, 500m CPU)

### Frontend Deployment (06-frontend-deployment.yaml)
- **Replicas:** 2 (initial)
- **Image:** frontend:latest
- **Port:** 3000
- **Health Checks:** HTTP probes on port 3000
- **Resources:** Requests (128Mi mem, 100m CPU), Limits (256Mi mem, 500m CPU)

### HPA (08-backend-hpa.yaml & 09-frontend-hpa.yaml)
- **Min Replicas:** 2
- **Max Replicas:** 5
- **CPU Target:** Scale when average CPU > 70%
- **Memory Target:** Scale when average Memory > 80%
- **Scale Up:** Aggressive (immediate)
- **Scale Down:** Conservative (5 min stabilization)

## 🔄 Auto-Scaling Behavior

The HPA automatically scales pods based on:

1. **Scale Up Triggers:**
   - CPU usage > 70% average
   - Memory usage > 80% average
   - Immediate scaling with max 100% increase per 30 seconds

2. **Scale Down Triggers:**
   - CPU usage < 70% AND Memory < 80%
   - After 5 minutes of stable low usage
   - Max 50% decrease per minute

3. **Example Flow:**
   ```
   Initial state: 2 replicas
   ↓
   High traffic arrives (CPU 85%)
   ↓
   HPA detects threshold exceeded
   ↓
   Scales to 4 replicas in 2 iterations (2 → 3 → 4)
   ↓
   Load distributes, CPU drops to 65%
   ↓
   After 5 mins stable, scales down: 4 → 2
   ```

## 📁 Persistent Storage Details

### MongoDB Persistence

1. **PVC Request:** 5Gi of storage
2. **Storage Class:** standard (minikube default)
3. **Mount Point:** /data/db inside container
4. **Data Survival:** Survives pod restarts and recreations

Verify persistence:
```bash
# Check PVC
kubectl get pvc

# Describe PVC
kubectl describe pvc mongodb-pvc

# Check storage usage
kubectl exec -it <mongodb-pod> -- du -sh /data/db
```

## 🔧 Common Commands

### Useful Kubectl Commands

```bash
# Get all resources
kubectl get all

# Watch resources in real-time
kubectl get pods -w

# Check resource usage
kubectl top pods
kubectl top nodes

# Edit resource
kubectl edit deployment backend

# Delete resource
kubectl delete deployment backend

# Restart pods
kubectl rollout restart deployment/backend

# Check deployment history
kubectl rollout history deployment/backend

# Scale manually
kubectl scale deployment backend --replicas=3
```

### Troubleshooting Commands

```bash
# Check pod events
kubectl describe pod <pod-name>

# View recent logs
kubectl logs --tail=50 <pod-name>

# Debug pod
kubectl run -it debug --image=alpine --rm -- sh

# Port forward to local machine
kubectl port-forward svc/backend-service 3001:3001

# Check API server logs
kubectl get events
```

## 🌐 Exposing with ngrok (Optional)

To expose your application externally:

```bash
# Install ngrok
# Windows: choco install ngrok
# Mac: brew install ngrok
# Linux: curl https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.zip

# Get minikube IP
$MINIKUBE_IP = minikube ip

# Expose frontend
ngrok http --domain=your-subdomain.ngrok.io http://$MINIKUBE_IP:30000

# Expose backend (different terminal)
ngrok http --domain=your-api-subdomain.ngrok.io http://$MINIKUBE_IP:30001

# Expose dashboard
kubectl proxy --port=8001
ngrok http http://localhost:8001
```

## 📊 Monitoring HPA Scaling

```bash
# Watch HPA in real-time
kubectl get hpa -w

# Detailed HPA metrics
kubectl describe hpa backend-hpa

# Generate load to test scaling
kubectl run -it load-test --image=busybox --rm -- sh
# Inside container:
wget -O- http://backend-service:3001 &
while true; do wget -O- http://backend-service:3001; done

# Monitor pods scaling
kubectl get pods -w
```

## ✅ Deployment Checklist

- [ ] minikube started with --driver=docker
- [ ] Docker environment configured (eval $(minikube docker-env))
- [ ] Backend image built: `docker build -t backend:latest server/`
- [ ] Frontend image built: `docker build -t frontend:latest my-project/`
- [ ] All 9 YAML files applied in order
- [ ] All pods are Running: `kubectl get pods`
- [ ] All services show NodePort ports: `kubectl get svc`
- [ ] HPA status shows 2-5 replicas: `kubectl get hpa`
- [ ] Frontend accessible: `http://<MINIKUBE_IP>:30000`
- [ ] Backend accessible: `http://<MINIKUBE_IP>:30001`
- [ ] MongoDB persisting data: `kubectl exec -it <mongodb-pod> -- mongosh`
- [ ] Dashboard accessible: `minikube dashboard`

## 🛑 Cleanup

To remove all deployments:

```bash
# Delete all resources in kubernetes folder
kubectl delete -f kubernetes/

# Or delete individual resources
kubectl delete deployment mongodb backend frontend
kubectl delete service mongodb-service backend-service frontend-service
kubectl delete pvc mongodb-pvc
kubectl delete hpa backend-hpa frontend-hpa

# Stop minikube
minikube stop

# Delete minikube cluster
minikube delete
```

## 📝 Notes

- **Node.js/Express Backend:** Listens on port 3001, connects to MongoDB at mongodb-service:27017
- **React Frontend:** Built with Vite, served on port 3000
- **MongoDB:** Single replica running on port 27017 with 5Gi persistent storage
- **Auto-scaling:** Enabled on both frontend and backend with 2-5 replica range
- **Health Checks:** All deployments include liveness and readiness probes
- **Resource Limits:** Prevents resource starvation in minikube environment

## 🎓 Learning Outcomes

After completing this assignment, you understand:

✅ Kubernetes Deployments and Pods
✅ Kubernetes Services (NodePort type)
✅ PersistentVolumes and PersistentVolumeClaims
✅ HorizontalPodAutoscaler (HPA) with metrics
✅ Container health checks (liveness & readiness probes)
✅ Docker multi-stage builds
✅ Kubernetes resource requests and limits
✅ Cluster monitoring and troubleshooting
