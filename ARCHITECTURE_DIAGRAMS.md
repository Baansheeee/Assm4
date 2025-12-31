# Architecture & Flow Diagrams

## 1. Complete Application Architecture

```
╔════════════════════════════════════════════════════════════════════════════╗
║                    KUBERNETES CLUSTER (minikube)                           ║
║                                                                            ║
║  ┌──────────────────────────────────────────────────────────────────────┐ ║
║  │                       DEPLOYMENT LAYER                              │ ║
║  │                                                                      │ ║
║  │  ┌─────────────────────────┐      ┌─────────────────────────┐     │ ║
║  │  │   FRONTEND DEPLOYMENT   │      │   BACKEND DEPLOYMENT    │     │ ║
║  │  │                         │      │                         │     │ ║
║  │  │ Replicas: 2-5 (HPA)     │      │ Replicas: 2-5 (HPA)     │     │ ║
║  │  │                         │      │                         │     │ ║
║  │  │  Pod 1: React/Vite      │      │  Pod 1: Express/Node    │     │ ║
║  │  │  Port: 3000             │      │  Port: 3001             │     │ ║
║  │  │  │                      │      │  │                      │     │ ║
║  │  │  Pod 2: React/Vite      │      │  Pod 2: Express/Node    │     │ ║
║  │  │  Port: 3000             │      │  Port: 3001             │     │ ║
║  │  │  │                      │      │  │                      │     │ ║
║  │  │  Pod 3+ (auto-scaled)   │      │  Pod 3+ (auto-scaled)   │     │ ║
║  │  │  Port: 3000             │      │  Port: 3001             │     │ ║
║  │  │                         │      │                         │     │ ║
║  │  └────────────┬────────────┘      └────────────┬────────────┘     │ ║
║  │               │                                 │                   │ ║
║  │               │                                 │                   │ ║
║  │  ┌────────────▼──────────────────────────────────▼──────┐         │ ║
║  │  │          SERVICE LAYER (LoadBalancer)                │         │ ║
║  │  │                                                       │         │ ║
║  │  │  Frontend Service (NodePort:30000)                   │         │ ║
║  │  │  └─→ Routes traffic to frontend pods                 │         │ ║
║  │  │                                                       │         │ ║
║  │  │  Backend Service (NodePort:30001)                    │         │ ║
║  │  │  └─→ Routes traffic to backend pods                  │         │ ║
║  │  │                                                       │         │ ║
║  │  │  MongoDB Service (NodePort:30017)                    │         │ ║
║  │  │  └─→ Routes traffic to MongoDB pod                   │         │ ║
║  │  │                                                       │         │ ║
║  │  └──────────────────────────────────────────────────────┘         │ ║
║  │                                                                      │ ║
║  └──────────────────────────────────────────────────────────────────────┘ ║
║                                                                            ║
║  ┌──────────────────────────────────────────────────────────────────────┐ ║
║  │                    DATABASE LAYER                                   │ ║
║  │                                                                      │ ║
║  │  ┌─────────────────────────────────────────────────────────┐       │ ║
║  │  │           MONGODB DEPLOYMENT (1 Replica)              │       │ ║
║  │  │                                                         │       │ ║
║  │  │  MongoDB Pod                                           │       │ ║
║  │  │  ├─ Port: 27017                                        │       │ ║
║  │  │  ├─ Image: mongo:7.0                                   │       │ ║
║  │  │  └─ Storage Mount: /data/db                            │       │ ║
║  │  │                                                         │       │ ║
║  │  │      │                                                  │       │ ║
║  │  │      ▼                                                  │       │ ║
║  │  │  ┌─────────────────────────────────────┐              │       │ ║
║  │  │  │   PersistentVolumeClaim (5Gi)      │              │       │ ║
║  │  │  │   └─ Storage: /data/db              │              │       │ ║
║  │  │  │   └─ Persists across pod restarts   │              │       │ ║
║  │  │  └─────────────────────────────────────┘              │       │ ║
║  │  │                                                         │       │ ║
║  │  └─────────────────────────────────────────────────────────┘       │ ║
║  │                                                                      │ ║
║  └──────────────────────────────────────────────────────────────────────┘ ║
║                                                                            ║
║  ┌──────────────────────────────────────────────────────────────────────┐ ║
║  │                    AUTO-SCALING LAYER (HPA)                         │ ║
║  │                                                                      │ ║
║  │  Backend HPA Monitor                                                │ ║
║  │  ├─ Target: backend-deployment                                      │ ║
║  │  ├─ Min Replicas: 2                                                │ ║
║  │  ├─ Max Replicas: 5                                                │ ║
║  │  ├─ CPU Threshold: 70%                                             │ ║
║  │  └─ Memory Threshold: 80%                                          │ ║
║  │                                                                      │ ║
║  │  Frontend HPA Monitor                                               │ ║
║  │  ├─ Target: frontend-deployment                                     │ ║
║  │  ├─ Min Replicas: 2                                                │ ║
║  │  ├─ Max Replicas: 5                                                │ ║
║  │  ├─ CPU Threshold: 70%                                             │ ║
║  │  └─ Memory Threshold: 80%                                          │ ║
║  │                                                                      │ ║
║  └──────────────────────────────────────────────────────────────────────┘ ║
║                                                                            ║
╚════════════════════════════════════════════════════════════════════════════╝
         │               │                  │
         │               │                  │
         ▼               ▼                  ▼
    30000           30001                30017
    (Frontend)      (Backend)            (MongoDB)
    NodePort        NodePort             NodePort

         │               │                  │
         │               │                  │
    ┌────▼───────┬───────▼────────┬────────▼─────┐
    │  External Access via NodePort           │
    │                                         │
    │  Accessible from: http://MINIKUBE_IP   │
    │                                         │
    └─────────────────────────────────────────┘
```

---

## 2. Data Flow Architecture

```
┌─────────────────────────────────────────────────────────┐
│              USER ACCESS (Browser)                      │
└────────────────┬────────────────────────────────────────┘
                 │
                 │ HTTP Request
                 │ http://MINIKUBE_IP:30000
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│         FRONTEND SERVICE (NodePort: 30000)              │
│         Load Balancer for Frontend Pods                │
└────────┬──────────────┬──────────────┬──────────────────┘
         │              │              │
    (30%)│          (30%)│          (40%)│
        ▼              ▼              ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│ Frontend-1   │ │ Frontend-2   │ │ Frontend-3   │
│ React/Vite   │ │ React/Vite   │ │ React/Vite   │
│ Port: 3000   │ │ Port: 3000   │ │ Port: 3000   │
└──────┬───────┘ └──────┬───────┘ └──────┬───────┘
       │                │                │
       │ HTTP Req: GET /api/products     │
       │                │                │
       └────────────────┼────────────────┘
                        │
                        │ Backend Service DNS: backend-service
                        │ Port: 3001
                        ▼
┌─────────────────────────────────────────────────────────┐
│         BACKEND SERVICE (NodePort: 30001)               │
│         Load Balancer for Backend Pods                 │
└────────┬──────────────┬──────────────┬──────────────────┘
         │              │              │
    (35%)│          (35%)│          (30%)│
        ▼              ▼              ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│ Backend-1    │ │ Backend-2    │ │ Backend-3    │
│ Express/Node │ │ Express/Node │ │ Express/Node │
│ Port: 3001   │ │ Port: 3001   │ │ Port: 3001   │
└──────┬───────┘ └──────┬───────┘ └──────┬───────┘
       │                │                │
       │ DB Query: find({category: X})  │
       │                │                │
       └────────────────┼────────────────┘
                        │
                        │ MongoDB Service DNS: mongodb-service
                        │ Port: 27017
                        ▼
┌─────────────────────────────────────────────────────────┐
│         MONGODB SERVICE (NodePort: 30017)               │
│         Exposes MongoDB                                │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
            ┌─────────────────────┐
            │   MongoDB Pod       │
            │   Port: 27017       │
            └────────┬────────────┘
                     │
                     │ Data: /data/db
                     ▼
            ┌─────────────────────┐
            │   PersistentVolume  │
            │   5Gi Storage       │
            │   (Persistent Data) │
            └─────────────────────┘
```

---

## 3. Auto-Scaling Flow

```
┌────────────────────────────────────────────────────────────┐
│                  TIME: t=0 (Low Traffic)                   │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 45%                             │     │
│  │  ├─ Current Memory: 55%                          │     │
│  │  ├─ Current Replicas: 2                          │     │
│  │  └─ Status: STABLE ✓                             │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [████░░░░░░] 45% CPU    Pod 2 [███░░░░░░░░] 50%   │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ Time passes... Traffic increases
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│                  TIME: t=5min (High Traffic)               │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 78% ⚠️ EXCEEDS 70%             │     │
│  │  ├─ Current Memory: 65%                          │     │
│  │  ├─ Current Replicas: 2 → SCALE UP              │     │
│  │  └─ Action: Add 1 pod (100% increase)            │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [████████] 78% CPU    Pod 2 [████████] 75%        │
│  Pod 3 CREATING...                                        │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ 30 seconds later
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│                 TIME: t=5:30min (Still High)               │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 72% ⚠️ STILL HIGH              │     │
│  │  ├─ Current Memory: 68%                          │     │
│  │  ├─ Current Replicas: 3 → SCALE UP AGAIN         │     │
│  │  └─ Action: Add 1 more pod (33% increase)        │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [███████░] 72%  Pod 2 [███████░] 71%              │
│  Pod 3 [███████░] 70%  Pod 4 CREATING...                 │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ Traffic reduces gradually
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│               TIME: t=10min (Traffic Drops)                │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 45% ✓ BELOW 70%                │     │
│  │  ├─ Current Memory: 50% ✓ BELOW 80%             │     │
│  │  ├─ Current Replicas: 4                          │     │
│  │  ├─ Stabilization Window: 0/300 seconds          │     │
│  │  └─ Status: Waiting before scale down...         │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [███░░░░░] 45%  Pod 2 [████░░░░░] 50%             │
│  Pod 3 [███░░░░░] 48%  Pod 4 [██░░░░░░░░] 40%            │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ Wait 5 minutes at low load
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│           TIME: t=15min (Traffic Still Low)                │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 42% ✓ STABLE LOW               │     │
│  │  ├─ Current Memory: 48% ✓ STABLE LOW            │     │
│  │  ├─ Current Replicas: 4 → SCALE DOWN             │     │
│  │  ├─ Stabilization Window: 300/300 seconds ✓      │     │
│  │  └─ Action: Remove pod (50% decrease max)        │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [███░░░░░] 42%  Pod 2 [████░░░░░] 48%             │
│  Pod 3 [███░░░░░] 45%  Pod 4 TERMINATING...              │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ 30 seconds later
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│           TIME: t=15:30min (Back to Normal)                │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 40% ✓ LOW                       │     │
│  │  ├─ Current Memory: 46% ✓ LOW                    │     │
│  │  ├─ Current Replicas: 3 → CONTINUE SCALE DOWN    │     │
│  │  └─ Stabilization Window: 0/300 seconds          │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [██░░░░░░░] 40%  Pod 2 [███░░░░░░] 46%            │
│  Pod 3 TERMINATING...                                     │
│                                                            │
└────────────────────────────────────────────────────────────┘
                           │
                           │ Wait 5 minutes again
                           │
                           ▼
┌────────────────────────────────────────────────────────────┐
│            TIME: t=20min (Initial State)                   │
│                                                            │
│  ┌──────────────────────────────────────────────────┐     │
│  │  Backend HPA Status                              │     │
│  │  ├─ Current CPU: 38%                             │     │
│  │  ├─ Current Memory: 44%                          │     │
│  │  ├─ Current Replicas: 2 (MINIMUM)                │     │
│  │  └─ Status: STABLE ✓ Back to initial state       │     │
│  └──────────────────────────────────────────────────┘     │
│                                                            │
│  Pod 1 [██░░░░░░░] 38% CPU    Pod 2 [███░░░░░░░░] 44%   │
│                                                            │
└────────────────────────────────────────────────────────────┘

Summary of Scaling Events:
├─ t=0:    2 replicas (initial)
├─ t=5:    3 replicas (CPU 78% > 70% threshold) ↑
├─ t=5:30: 4 replicas (CPU 72% > 70% threshold) ↑
├─ t=10:   4 replicas (CPU 45% < 70%, wait 5 min)
├─ t=15:   3 replicas (waited 5 min, scale down) ↓
├─ t=15:30: 3 replicas (wait another 5 min)
├─ t=20:   2 replicas (waited 5 min, at minimum) ↓
└─ t=20+:  2 replicas (stable)
```

---

## 4. Kubernetes Object Relationships

```
┌──────────────────────────────────────────────────┐
│         HorizontalPodAutoscaler (HPA)            │
│  ┌──────────────────────────────────────────┐   │
│  │ monitors                                  │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ adjusts
                      │ replicas count
                      ▼
┌──────────────────────────────────────────────────┐
│            Deployment                           │
│  backend-deployment                             │
│  ┌──────────────────────────────────────────┐   │
│  │ desired replicas: 2-5                    │   │
│  │ template: Pod spec                       │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ manages
                      │ creates/deletes
                      ▼
┌──────────────────────────────────────────────────┐
│         ReplicaSet                              │
│  backend-xxxxx                                  │
│  ┌──────────────────────────────────────────┐   │
│  │ replicas: 2                              │   │
│  │ manages Pod lifecycle                    │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ creates
                      │ owns
              ┌───────┼───────┐
              ▼       ▼       ▼
        ┌──────────┐ ┌──────────┐ ┌──────────┐
        │ Pod 1    │ │ Pod 2    │ │ Pod 3    │
        │ running  │ │ running  │ │ pending  │
        └──────────┘ └──────────┘ └──────────┘


┌──────────────────────────────────────────────────┐
│              Service                            │
│  backend-service                                │
│  ┌──────────────────────────────────────────┐   │
│  │ selector: app=backend                    │   │
│  │ type: NodePort                           │   │
│  │ port: 3001 → targetPort: 3001            │   │
│  │ nodePort: 30001                          │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ load balances
                      │ routes traffic to
              ┌───────┼───────┐
              ▼       ▼       ▼
        ┌──────────┐ ┌──────────┐ ┌──────────┐
        │ Pod 1    │ │ Pod 2    │ │ Pod 3    │
        │          │ │          │ │          │
        │(30% req) │ │(40% req) │ │(30% req) │
        └──────────┘ └──────────┘ └──────────┘


┌──────────────────────────────────────────────────┐
│     PersistentVolumeClaim (PVC)                 │
│  mongodb-pvc                                    │
│  ┌──────────────────────────────────────────┐   │
│  │ requests: 5Gi storage                    │   │
│  │ accessMode: ReadWriteOnce                │   │
│  │ storageClass: standard                   │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ binds to
                      ▼
┌──────────────────────────────────────────────────┐
│       PersistentVolume (PV)                     │
│  pvc-xxxxx                                      │
│  ┌──────────────────────────────────────────┐   │
│  │ capacity: 5Gi                            │   │
│  │ accessMode: ReadWriteOnce                │   │
│  │ path: /var/lib/kubelet/pv-data/...       │   │
│  └──────────────────────────────────────────┘   │
└─────────────────────┬──────────────────────────┘
                      │
                      │ mounted by
                      ▼
┌──────────────────────────────────────────────────┐
│              Pod                                │
│  mongodb-xxxxx                                  │
│  ┌──────────────────────────────────────────┐   │
│  │ Volume Mount: /data/db                   │   │
│  │ Container: mongodb                       │   │
│  │ Port: 27017                              │   │
│  └──────────────────────────────────────────┘   │
└──────────────────────────────────────────────────┘
```

---

## 5. Deployment Process Flow

```
START
  │
  ├─ Step 1: Start minikube
  │  └─ minikube start --driver=docker
  │
  ├─ Step 2: Setup Docker environment
  │  └─ minikube docker-env | Invoke-Expression
  │
  ├─ Step 3: Build images
  │  ├─ docker build -t backend:latest server/
  │  │  ├─ Read Dockerfile
  │  │  ├─ npm install
  │  │  ├─ Build application
  │  │  └─ Create image in minikube
  │  │
  │  └─ docker build -t frontend:latest my-project/
  │     ├─ Read Dockerfile
  │     ├─ npm install
  │     ├─ npm run build
  │     ├─ Copy to serve
  │     └─ Create image in minikube
  │
  ├─ Step 4: Apply Kubernetes manifests
  │  ├─ kubectl apply -f 01-mongodb-pvc.yaml
  │  │  └─ Create PersistentVolumeClaim
  │  │
  │  ├─ kubectl apply -f 02-mongodb-deployment.yaml
  │  │  ├─ Create Deployment object
  │  │  ├─ Create ReplicaSet
  │  │  └─ Schedule Pod
  │  │
  │  ├─ kubectl apply -f 03-mongodb-service.yaml
  │  │  └─ Create Service for MongoDB
  │  │
  │  ├─ kubectl apply -f 04-backend-deployment.yaml
  │  │  ├─ Create Deployment object
  │  │  ├─ Create ReplicaSet
  │  │  └─ Schedule 2 Pods
  │  │
  │  ├─ kubectl apply -f 05-backend-service.yaml
  │  │  └─ Create Service for Backend
  │  │
  │  ├─ kubectl apply -f 06-frontend-deployment.yaml
  │  │  ├─ Create Deployment object
  │  │  ├─ Create ReplicaSet
  │  │  └─ Schedule 2 Pods
  │  │
  │  ├─ kubectl apply -f 07-frontend-service.yaml
  │  │  └─ Create Service for Frontend
  │  │
  │  ├─ kubectl apply -f 08-backend-hpa.yaml
  │  │  └─ Create HPA controller
  │  │
  │  └─ kubectl apply -f 09-frontend-hpa.yaml
  │     └─ Create HPA controller
  │
  ├─ Step 5: Wait for Pods
  │  ├─ kubectl wait --for=condition=ready pod -l app=mongodb
  │  ├─ kubectl wait --for=condition=ready pod -l app=backend
  │  └─ kubectl wait --for=condition=ready pod -l app=frontend
  │
  ├─ Step 6: Get access URLs
  │  ├─ minikube ip → Get cluster IP
  │  ├─ Frontend: http://IP:30000
  │  ├─ Backend: http://IP:30001
  │  └─ MongoDB: IP:30017
  │
  └─ END
     All resources deployed and running!
```

---

## 6. Request Flow Through the System

```
User → Browser
  │
  └─ GET http://192.168.49.2:30000/products
     │
     ▼
Frontend Service (NodePort 30000)
  │ Load balances to frontend pods
  │
  ├─ Pod 1: 30% chance
  ├─ Pod 2: 40% chance
  └─ Pod 3: 30% chance (if 3+ replicas)
     │
     ▼ (Pod 2 selected)
Frontend Pod 2 (React/Vite)
  │ Browser renders UI
  │ User clicks "View Products"
  │ React makes API call
  │
  └─ POST http://backend-service:3001/api/v1/product/get-products
     │
     ▼
Backend Service (Internal DNS)
  │ Load balances to backend pods
  │
  ├─ Pod 1: 35% chance
  ├─ Pod 2: 35% chance
  └─ Pod 3: 30% chance (if 3+ replicas)
     │
     ▼ (Pod 1 selected)
Backend Pod 1 (Express/Node)
  │ Receives HTTP request
  │ Router matches /api/v1/product/get-products
  │ Calls productHandlers.js
  │
  └─ Query MongoDB
     │
     └─ db.find({...})
        │
        ▼
MongoDB Service (Internal DNS)
  │ Routes to MongoDB pod
  │
  └─ mongodb-service:27017
     │
     ▼
MongoDB Pod (mongo:7.0)
  │ Receives query
  │ Searches database
  │ Returns results
  │
  ▼
MongoDB PersistentVolume (/data/db)
  │ Physical storage on minikube node
  │ Data survives pod restarts


Response Flow (Reverse):
MongoDB → MongoDB Service → Backend Pod 1
  │ Sends back product data
  │
  └─ { products: [...], count: 42 }
     │
     ▼
Backend Pod 1 → Backend Service
  │ Returns HTTP 200 response
  │
  └─ { status: "ok", data: [...] }
     │
     ▼
Frontend Pod 2 → Frontend Service
  │ Receives JSON response
  │ Renders product list
  │
  ▼
Browser
  │ Displays products to user
  │
  ✓ User sees: [Product 1] [Product 2] [Product 3] ...
```

---

This visual guide helps understand how all Kubernetes components interact and how traffic flows through your application!
