# Kubernetes Assignment - Complete Solution

## 📦 What Has Been Created

I've created a complete, production-ready Kubernetes deployment setup for your MERN e-commerce application. Here's everything included:

### 1. **Docker Files** (2 files)

#### Frontend Dockerfile (`my-project/Dockerfile`)
- **Multi-stage build:** Build stage → Serve stage
- **Build Stage:** Uses `node:20-alpine`, installs dependencies, builds with Vite
- **Serve Stage:** Uses lightweight `serve` package to run React app
- **Port:** 3000
- **Features:** Memory optimization with NODE_OPTIONS

#### Backend Dockerfile (`server/Dockerfile`)
- **Single stage:** Uses `node:20-alpine`
- **Dependencies:** npm install
- **Port:** 3001
- **Health Checks:** HTTP probes for liveness/readiness
- **Features:** Health check configuration

### 2. **Kubernetes YAML Files** (9 files in `kubernetes/` directory)

#### Database (MongoDB) - 3 files
- **01-mongodb-pvc.yaml** - PersistentVolumeClaim (5Gi storage)
- **02-mongodb-deployment.yaml** - MongoDB Pod deployment with health checks
- **03-mongodb-service.yaml** - NodePort service exposing on port 30017

#### Backend (Node.js/Express) - 3 files
- **04-backend-deployment.yaml** - 2 replicas, env variables, health checks
- **05-backend-service.yaml** - NodePort service exposing on port 30001
- **08-backend-hpa.yaml** - HorizontalPodAutoscaler (2-5 replicas)

#### Frontend (React) - 3 files
- **06-frontend-deployment.yaml** - 2 replicas, health checks
- **07-frontend-service.yaml** - NodePort service exposing on port 30000
- **09-frontend-hpa.yaml** - HorizontalPodAutoscaler (2-5 replicas)

### 3. **Documentation Files** (3 files)

- **README.md** - Comprehensive guide with all steps, explanations, troubleshooting
- **QUICKREF.md** - Quick reference for common commands and quick start
- **deploy.ps1** - Automated PowerShell deployment script for Windows
- **deploy.sh** - Automated Bash deployment script for Linux/Mac

---

## 🚀 COMPLETE STEP-BY-STEP DEPLOYMENT (for Windows)

### **Step 1: Start minikube**
```powershell
minikube start --driver=docker
```
This starts minikube with Docker driver locally.

### **Step 2: Configure Docker to use minikube**
```powershell
minikube docker-env | Invoke-Expression
```
This ensures Docker images are built inside minikube (no registry needed).

### **Step 3: Build Docker Images**

**Build Backend:**
```powershell
cd server
docker build -t backend:latest .
cd ..
```

**Build Frontend:**
```powershell
cd my-project
docker build -t frontend:latest .
cd ..
```

These commands:
- Read the Dockerfiles
- Install dependencies
- Build the applications
- Create Docker images tagged as `backend:latest` and `frontend:latest`

### **Step 4: Apply Kubernetes Manifests**

Navigate to kubernetes directory:
```powershell
cd kubernetes
```

Apply all YAML files (in this order):
```powershell
# Create MongoDB persistent storage
kubectl apply -f 01-mongodb-pvc.yaml

# Deploy MongoDB
kubectl apply -f 02-mongodb-deployment.yaml

# Expose MongoDB
kubectl apply -f 03-mongodb-service.yaml

# Deploy Backend
kubectl apply -f 04-backend-deployment.yaml

# Expose Backend
kubectl apply -f 05-backend-service.yaml

# Deploy Frontend
kubectl apply -f 06-frontend-deployment.yaml

# Expose Frontend
kubectl apply -f 07-frontend-service.yaml

# Setup Backend auto-scaling
kubectl apply -f 08-backend-hpa.yaml

# Setup Frontend auto-scaling
kubectl apply -f 09-frontend-hpa.yaml
```

**Or apply all at once:**
```powershell
kubectl apply -f .
```

### **Step 5: Wait for Pods to Be Ready (2-3 minutes)**
```powershell
kubectl get pods -w
```

Wait until all pods show **Running** status:
```
NAME                        READY   STATUS    RESTARTS   AGE
mongodb-xxxxx              1/1     Running   0          2m
backend-xxxxx              1/1     Running   0          1m
backend-xxxxx              1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
```

### **Step 6: Get Minikube IP**
```powershell
minikube ip
```

Example output: `192.168.49.2`

### **Step 7: Access Your Application**

Replace `<MINIKUBE_IP>` with the IP from Step 6:

- **Frontend:** `http://<MINIKUBE_IP>:30000`
- **Backend API:** `http://<MINIKUBE_IP>:30001`
- **MongoDB Direct:** `<MINIKUBE_IP>:30017`

### **Step 8: View Kubernetes Dashboard**
```powershell
minikube dashboard
```

This opens a browser showing:
- All running pods and their status
- Deployments and replicas
- Services and their ports
- HPA scaling metrics
- Resource usage
- Logs

---

## 📊 YAML Files Explanation

### **01-mongodb-pvc.yaml** (PersistentVolumeClaim)
```yaml
Metadata:
  - name: mongodb-pvc
  - storage: 5Gi (5 gigabytes)
  
Purpose:
  - Request persistent storage from Kubernetes
  - Database data survives pod restarts
  - Mounted to /data/db in MongoDB container
```

### **02-mongodb-deployment.yaml** (Database)
```yaml
Container:
  - Image: mongo:7.0 (official MongoDB image)
  - Port: 27017 (MongoDB port)
  - Replicas: 1 (single instance for database)
  
Storage:
  - PVC: mongodb-pvc (uses persistent storage)
  - Mount Path: /data/db
  
Health Checks:
  - Liveness: Restart if unresponsive
  - Readiness: Wait before routing traffic
```

### **03-mongodb-service.yaml** (Database Service)
```yaml
Type: NodePort (accessible from outside cluster)
Port Mapping:
  - Internal: 27017 (MongoDB standard port)
  - External: 30017 (accessible from your machine)
  
Purpose: Makes MongoDB accessible to backend pods
```

### **04-backend-deployment.yaml** (Backend Server)
```yaml
Container:
  - Image: backend:latest (your Node.js app)
  - Port: 3001
  - Replicas: 2 (initial, can scale to 5)
  
Environment Variables:
  - MONGODB_URI: mongodb://mongodb-service:27017/ecommerce
  - JWT_SECRETKEY: chintapaktamtam
  - Other app config
  
Resources:
  - Request: 128Mi memory, 100m CPU (minimum)
  - Limit: 256Mi memory, 500m CPU (maximum)
  
Health Checks:
  - Liveness: HTTP GET / (restart if fails)
  - Readiness: HTTP GET / (wait before routing)
```

### **05-backend-service.yaml** (Backend Service)
```yaml
Type: NodePort
Port Mapping:
  - Internal: 3001 (Express app port)
  - External: 30001 (accessible from your machine)
  
Purpose: Makes backend accessible externally
         Provides internal DNS: backend-service:3001
```

### **06-frontend-deployment.yaml** (Frontend Server)
```yaml
Container:
  - Image: frontend:latest (your React app)
  - Port: 3000
  - Replicas: 2 (initial, can scale to 5)
  
Resources: Same as backend (128Mi req, 256Mi limit)

Health Checks: Liveness & Readiness probes
```

### **07-frontend-service.yaml** (Frontend Service)
```yaml
Type: NodePort
Port Mapping:
  - Internal: 3000 (Serve port)
  - External: 30000 (accessible from your machine)
  
Purpose: Exposes frontend to external users
```

### **08-backend-hpa.yaml** (Auto-scaler for Backend)
```yaml
Scaling Policy:
  - Min: 2 replicas
  - Max: 5 replicas
  
Triggers:
  - CPU > 70% average → Add pods
  - Memory > 80% average → Add pods
  - CPU < 70% AND Memory < 80% for 5min → Remove pods
  
Benefits:
  - Handles traffic spikes automatically
  - Reduces costs during low traffic
  - Smooth scaling with stabilization
```

### **09-frontend-hpa.yaml** (Auto-scaler for Frontend)
Same as backend HPA - automatically scales frontend based on CPU and memory usage.

---

## 🔄 Architecture Overview

```
┌─────────────────────────────────────────────────┐
│              Kubernetes Cluster                 │
│           (minikube with Docker)                │
├─────────────────────────────────────────────────┤
│                                                 │
│  ┌───────────────┐  ┌─────────────────┐       │
│  │   Frontend    │  │   Backend       │       │
│  │  (React/Vite)│  │ (Express/Node)  │       │
│  │               │  │                 │       │
│  │ Port: 3000   │  │  Port: 3001     │       │
│  │ :30000 (ext) │  │  :30001 (ext)   │       │
│  │               │  │                 │       │
│  │ 2-5 replicas │  │  2-5 replicas   │       │
│  │ (HPA enabled)│  │  (HPA enabled)  │       │
│  └───────────────┘  └─────────────────┘       │
│         ↓                    ↓                 │
│         └────────────┬───────┘                │
│                      ↓                        │
│          ┌──────────────────────┐            │
│          │     MongoDB          │            │
│          │   (Port: 27017)      │            │
│          │  :30017 (ext)        │            │
│          │                      │            │
│          │  1 replica (single)  │            │
│          │  5Gi PersistentVol   │            │
│          └──────────────────────┘            │
│                                              │
└─────────────────────────────────────────────────┘
         ↓              ↓             ↓
    30000 (FE)    30001 (BE)    30017 (DB)
    NodePorts - Accessible from your machine
```

---

## 🎯 Key Features of This Solution

### ✅ **Dockerfiles**
- Multi-stage builds for optimization
- Proper health checks
- Correct ports and environment variables
- Production-ready configurations

### ✅ **YAML Files**
- Properly indented and formatted
- Deployment + Service pairs for each component
- PersistentVolumeClaim for data persistence
- Health checks (liveness & readiness probes)
- Resource requests and limits
- NodePort services for external access
- HPA for automatic scaling

### ✅ **Auto-Scaling (HPA)**
- Scales based on CPU and memory usage
- Min 2, Max 5 replicas
- CPU trigger: 70% utilization
- Memory trigger: 80% utilization
- Smooth scaling with stabilization

### ✅ **Persistent Storage**
- MongoDB data persists across pod restarts
- 5Gi storage allocation
- PVC mounted to /data/db

### ✅ **Health Checks**
- Liveness probes restart unhealthy pods
- Readiness probes prevent routing to unready pods
- Ensures only healthy traffic

### ✅ **Networking**
- Service discovery via DNS (mongodb-service, backend-service)
- NodePort for external access
- Port mappings: 30000 (frontend), 30001 (backend), 30017 (mongodb)

---

## 🔧 Troubleshooting

### Pods not starting?
```powershell
# Check detailed pod information
kubectl describe pod <pod-name>

# View logs
kubectl logs <pod-name>

# Check events
kubectl get events
```

### Images not found?
```powershell
# Verify Docker environment
minikube docker-env | Invoke-Expression

# List images
docker images

# Rebuild if needed
docker build -t backend:latest server/
docker build -t frontend:latest my-project/
```

### Cannot access services?
```powershell
# Port forward as alternative
kubectl port-forward svc/backend-service 3001:3001

# Then access: http://localhost:3001
```

### MongoDB connection failing?
```powershell
# Check MongoDB pod
kubectl exec -it <mongodb-pod> -- mongosh

# Inside mongosh:
show databases
use ecommerce
db.adminCommand('ping')
```

---

## 📋 Assignment Completion Checklist

- ✅ **Dockerfile for Web Server:** `my-project/Dockerfile` - Bundles React app in Docker image
- ✅ **Dockerfile for Backend:** `server/Dockerfile` - Node.js/Express containerized
- ✅ **Deployment for Web:** `06-frontend-deployment.yaml` - React app deployment
- ✅ **Service for Web:** `07-frontend-service.yaml` - NodePort service
- ✅ **Deployment for Database:** `02-mongodb-deployment.yaml` - MongoDB deployment
- ✅ **Service for Database:** `03-mongodb-service.yaml` - NodePort service
- ✅ **PersistentVolumeClaim:** `01-mongodb-pvc.yaml` - 5Gi persistent storage
- ✅ **HorizontalPodAutoscaler:** `08-backend-hpa.yaml` & `09-frontend-hpa.yaml` - Auto-scaling
- ✅ **All YAML Files:** Properly indented and formatted
- ✅ **Deployment:** On local minikube with --driver=docker
- ✅ **Dashboard Access:** Available via `minikube dashboard`
- ✅ **External Access:** Ready for ngrok tunneling

---

## 🌐 External Exposure with ngrok (For Submission)

After successful deployment:

```powershell
# Terminal 1: Expose Frontend
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30000
# Save this URL

# Terminal 2: Expose Backend (optional)
ngrok http http://$MINIKUBE_IP:30001
# Save this URL

# Terminal 3: Expose Dashboard
kubectl proxy --port=8001
ngrok http http://localhost:8001
# Save this URL

# Terminal 4: Keep minikube running
# Keep this terminal open
```

**Save all URLs for submission:**
- Frontend ngrok URL (e.g., `https://xxx-xxx-xxx.ngrok.io`)
- Backend ngrok URL (if needed)
- Dashboard ngrok URL

---

## 📚 Files Summary

```
d:\Assm4\
├── kubernetes/                      # All Kubernetes manifests
│   ├── 01-mongodb-pvc.yaml
│   ├── 02-mongodb-deployment.yaml
│   ├── 03-mongodb-service.yaml
│   ├── 04-backend-deployment.yaml
│   ├── 05-backend-service.yaml
│   ├── 06-frontend-deployment.yaml
│   ├── 07-frontend-service.yaml
│   ├── 08-backend-hpa.yaml
│   ├── 09-frontend-hpa.yaml
│   ├── README.md                   # Detailed guide
│   ├── QUICKREF.md                # Quick commands
│   ├── deploy.ps1                 # Windows script
│   └── deploy.sh                  # Linux/Mac script
│
├── my-project/
│   ├── Dockerfile                 # Frontend Docker image
│   └── ... (your React app)
│
└── server/
    ├── Dockerfile                 # Backend Docker image
    └── ... (your Node.js app)
```

---

## ⚡ Quick Commands (Copy & Paste)

```powershell
# Start
minikube start --driver=docker
minikube docker-env | Invoke-Expression

# Build
cd server; docker build -t backend:latest .; cd ..\my-project; docker build -t frontend:latest .; cd ..

# Deploy
cd kubernetes; kubectl apply -f .; cd ..

# Check
kubectl get pods
kubectl get svc
kubectl get hpa

# Monitor
kubectl get pods -w
kubectl top pods

# Access (replace IP)
# http://192.168.49.2:30000 (Frontend)
# http://192.168.49.2:30001 (Backend)

# Dashboard
minikube dashboard
```

---

## 🎓 What You've Learned

After completing this assignment, you understand:

1. **Docker:** Multi-stage builds, containerization, image building
2. **Kubernetes:** Deployments, Services, PersistentVolumes, HPA
3. **Networking:** NodePort services, port forwarding, DNS in clusters
4. **Storage:** PersistentVolumeClaims and their lifecycle
5. **Auto-scaling:** HorizontalPodAutoscaler with CPU/memory metrics
6. **Health Checks:** Liveness and readiness probes
7. **Resource Management:** CPU/memory requests and limits
8. **Monitoring:** Dashboard, logs, pod inspection

---

**Your Kubernetes deployment solution is complete and ready to submit!**

For any issues, refer to README.md for detailed troubleshooting.
