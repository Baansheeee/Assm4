# Complete Assignment Checklist & Verification Guide

## ✅ Pre-Deployment Checklist

### System Requirements
- [ ] Windows with PowerShell
- [ ] minikube installed locally
- [ ] Docker Desktop installed and running
- [ ] kubectl installed
- [ ] Node.js and npm installed
- [ ] ngrok installed (for external access)
- [ ] Project folder: `d:\Assm4\`

### Project Structure
- [ ] `my-project/` (Frontend - React/Vite)
- [ ] `server/` (Backend - Node.js/Express)
- [ ] `kubernetes/` (YAML files)
- [ ] `server/.env` file exists with MONGODB_URI

### Docker Files Present
- [ ] `my-project/Dockerfile` exists
- [ ] `server/Dockerfile` exists
- [ ] Both files are properly formatted

---

## 🚀 Step-by-Step Deployment Verification

### Step 1: Start minikube
```powershell
minikube start --driver=docker
```

**Verification:**
- [ ] No errors in output
- [ ] Shows "Successfully started minikube"
- [ ] `minikube status` shows "Running"

### Step 2: Configure Docker
```powershell
minikube docker-env | Invoke-Expression
```

**Verification:**
- [ ] `docker ps` shows minikube containers
- [ ] No errors when running command

### Step 3: Build Backend Image
```powershell
cd server
docker build -t backend:latest .
```

**Verification:**
- [ ] Build completes without errors
- [ ] Last line shows "successfully tagged backend:latest"
- [ ] `docker images` shows backend image

### Step 4: Build Frontend Image
```powershell
cd ../my-project
docker build -t frontend:latest .
```

**Verification:**
- [ ] Build completes without errors
- [ ] Last line shows "successfully tagged frontend:latest"
- [ ] `docker images` shows frontend image

### Step 5: Apply Kubernetes Manifests
```powershell
cd ../kubernetes
kubectl apply -f .
```

**Verification:**
- [ ] All 9 YAML files applied successfully
- [ ] Output shows "created" for each resource:
  - [ ] persistentvolumeclaim/mongodb-pvc created
  - [ ] deployment.apps/mongodb created
  - [ ] service/mongodb-service created
  - [ ] deployment.apps/backend created
  - [ ] service/backend-service created
  - [ ] deployment.apps/frontend created
  - [ ] service/frontend-service created
  - [ ] horizontalpodautoscaler.autoscaling/backend-hpa created
  - [ ] horizontalpodautoscaler.autoscaling/frontend-hpa created

### Step 6: Wait for Pods
```powershell
kubectl get pods -w
```

**Verification:**
- [ ] Wait 2-3 minutes
- [ ] All pods show "Running" status
- [ ] No pods show "CrashLoopBackOff" or "Pending"
- [ ] READY column shows all containers running (1/1, 2/2, etc.)

**Expected final state:**
```
NAME                        READY   STATUS    RESTARTS   AGE
mongodb-xxxxx              1/1     Running   0          2m
backend-xxxxx              1/1     Running   0          1m
backend-xxxxx              1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
frontend-xxxxx             1/1     Running   0          1m
```

---

## 📊 Post-Deployment Verification

### Verify All Resources

#### Check Pods
```powershell
kubectl get pods -o wide
```

**Verify:**
- [ ] 5 pods total (1 mongodb + 2 backend + 2 frontend)
- [ ] All show "Running" status
- [ ] All show "1/1" or "2/2" in READY column
- [ ] RESTARTS column shows 0 (or low number)

#### Check Deployments
```powershell
kubectl get deployments
```

**Verify:**
- [ ] 3 deployments: mongodb, backend, frontend
- [ ] All show "DESIRED" = "CURRENT" = "READY"
- [ ] Example output:
  ```
  NAME       READY   UP-TO-DATE   AVAILABLE   AGE
  mongodb    1/1     1            1           2m
  backend    2/2     2            2           1m
  frontend   2/2     2            2           1m
  ```

#### Check Services
```powershell
kubectl get svc
```

**Verify:**
- [ ] 4 services: kubernetes, mongodb-service, backend-service, frontend-service
- [ ] All show "NodePort" type (except kubernetes which is ClusterIP)
- [ ] Port mappings visible:
  ```
  NAME                TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)
  mongodb-service     NodePort   10.96.xxx.xxx   <none>        27017:30017/TCP
  backend-service     NodePort   10.96.xxx.xxx   <none>        3001:30001/TCP
  frontend-service    NodePort   10.96.xxx.xxx   <none>        3000:30000/TCP
  ```

#### Check HPA Status
```powershell
kubectl get hpa
```

**Verify:**
- [ ] 2 HPAs: backend-hpa, frontend-hpa
- [ ] Both show "MINPODS" = 2, "MAXPODS" = 5
- [ ] Both show "REPLICAS" = 2 (or between 2-5)
- [ ] Example output:
  ```
  NAME             REFERENCE            TARGETS         MINPODS   MAXPODS   REPLICAS   AGE
  backend-hpa      Deployment/backend   35%/70%, 50%/80% 2         5         2          1m
  frontend-hpa     Deployment/frontend  40%/70%, 45%/80% 2         5         2          1m
  ```

#### Check Persistent Volume
```powershell
kubectl get pvc
```

**Verify:**
- [ ] Shows "mongodb-pvc"
- [ ] STATUS is "Bound"
- [ ] CAPACITY shows "5Gi"
- [ ] Example output:
  ```
  NAME          STATUS   VOLUME                     CAPACITY   ACCESS MODES   STORAGECLASS   AGE
  mongodb-pvc   Bound    pvc-xxxxxxxx-xxxx-xxxx-xx  5Gi        RWO            standard       2m
  ```

---

## 🔗 Network Access Verification

### Get Minikube IP
```powershell
minikube ip
```

**Verification:**
- [ ] Returns IP address (e.g., 192.168.49.2)
- [ ] Save this IP for accessing services

### Test Frontend Access
```powershell
$IP = minikube ip
curl http://$IP:30000
```

**Verification:**
- [ ] Returns HTML content (React app)
- [ ] No connection refused errors
- [ ] Browser can access: http://<IP>:30000

### Test Backend Access
```powershell
$IP = minikube ip
curl http://$IP:30001
```

**Verification:**
- [ ] Returns: "Hello, World from Elastic Beanstalk!"
- [ ] No connection refused errors
- [ ] Browser can access: http://<IP>:30001

### Test MongoDB Connection
```powershell
$IP = minikube ip
$POD = kubectl get pod -l app=mongodb -o jsonpath='{.items[0].metadata.name}'
kubectl exec -it $POD -- mongosh --eval "db.adminCommand('ping')"
```

**Verification:**
- [ ] Returns: `{ ok: 1 }`
- [ ] MongoDB is responding correctly

---

## 📈 HPA & Scaling Verification

### Check HPA Detailed Status
```powershell
kubectl describe hpa backend-hpa
kubectl describe hpa frontend-hpa
```

**Verify:**
- [ ] Shows scaling thresholds (70% CPU, 80% Memory)
- [ ] Shows min/max replicas (2/5)
- [ ] Shows current metrics

### Monitor Scaling in Real-Time
```powershell
kubectl get hpa -w
```

**Verify:**
- [ ] Watch replicas change as metrics change
- [ ] Can be triggered manually:
  ```powershell
  # Generate load (in separate terminal)
  kubectl run -it load-test --image=busybox --rm -- sh
  # Inside: wget -O- http://backend-service:3001 & while true; do wget -O- http://backend-service:3001; done
  ```

- [ ] Replicas should increase from 2 to 3-5 within 1-2 minutes
- [ ] When load stops, replicas decrease after 5 minutes of stability

---

## 🎯 Kubernetes Dashboard Verification

### Open Dashboard
```powershell
minikube dashboard
```

**Verify:**
- [ ] Opens browser to Kubernetes Dashboard
- [ ] Shows cluster name: "minikube"
- [ ] All pods visible in "Workloads" → "Pods"
- [ ] All services visible in "Service" section
- [ ] All deployments visible in "Workloads" → "Deployments"

### Check Dashboard Details

#### Workloads Section
- [ ] MongoDB pod running with 1 replica
- [ ] Backend deployment with 2+ replicas
- [ ] Frontend deployment with 2+ replicas
- [ ] All pods show "Running" status

#### Services Section
- [ ] mongodb-service (NodePort 30017)
- [ ] backend-service (NodePort 30001)
- [ ] frontend-service (NodePort 30000)
- [ ] All services show endpoints

#### Storage Section
- [ ] mongodb-pvc visible
- [ ] Status shows "Bound"
- [ ] Capacity shows "5Gi"

---

## 📋 YAML Files Verification

### Check All 9 Files Exist
```powershell
cd kubernetes
ls -la *.yaml
```

**Verify:**
- [ ] 01-mongodb-pvc.yaml
- [ ] 02-mongodb-deployment.yaml
- [ ] 03-mongodb-service.yaml
- [ ] 04-backend-deployment.yaml
- [ ] 05-backend-service.yaml
- [ ] 06-frontend-deployment.yaml
- [ ] 07-frontend-service.yaml
- [ ] 08-backend-hpa.yaml
- [ ] 09-frontend-hpa.yaml

### Validate YAML Syntax
```powershell
kubectl apply -f . --dry-run=client -o yaml
```

**Verify:**
- [ ] No syntax errors shown
- [ ] All resources would be created
- [ ] No "error" or "invalid" messages

### Check YAML Content

#### PVC (01-mongodb-pvc.yaml)
- [ ] Contains PersistentVolumeClaim
- [ ] Requests 5Gi storage
- [ ] Access mode: ReadWriteOnce
- [ ] StorageClass: standard

#### MongoDB Deployment (02-mongodb-deployment.yaml)
- [ ] Contains Deployment
- [ ] Image: mongo:7.0
- [ ] Replicas: 1
- [ ] Mount path: /data/db
- [ ] Health checks configured
- [ ] Resources requests/limits set

#### Services (03-mongodb-service.yaml, 05-backend-service.yaml, 07-frontend-service.yaml)
- [ ] Type: NodePort
- [ ] Correct ports mapped
- [ ] Selectors match deployment labels
- [ ] Example: mongodb-service → port 27017:30017

#### Backend/Frontend Deployments (04, 06)
- [ ] Replicas: 2
- [ ] Image: backend:latest or frontend:latest
- [ ] Correct ports (3001 for backend, 3000 for frontend)
- [ ] Environment variables set
- [ ] Health checks (liveness & readiness)
- [ ] Resource requests/limits

#### HPA Files (08, 09)
- [ ] Type: HorizontalPodAutoscaler
- [ ] API version: autoscaling/v2
- [ ] Min replicas: 2, Max replicas: 5
- [ ] Metrics: CPU (70%), Memory (80%)
- [ ] Behavior configured (scaleUp/scaleDown)

---

## 🌐 Docker Image Verification

### List Built Images
```powershell
docker images | grep -E "backend|frontend"
```

**Verify:**
- [ ] backend:latest exists
- [ ] frontend:latest exists
- [ ] Both show reasonable size (100MB+)
- [ ] Both show recent creation date

### Inspect Image Details
```powershell
docker inspect backend:latest | Select-String -Pattern "ExposedPorts|Cmd|Env" -Context 2
docker inspect frontend:latest | Select-String -Pattern "ExposedPorts|Cmd|Env" -Context 2
```

**Verify:**
- [ ] backend: ExposedPort 3001, CMD shows "npm start"
- [ ] frontend: ExposedPort 3000, CMD shows "serve -s dist -l 3000"

---

## 🔒 Data Persistence Verification

### Create Test Data in MongoDB
```powershell
$POD = kubectl get pod -l app=mongodb -o jsonpath='{.items[0].metadata.name}'
kubectl exec -it $POD -- mongosh
```

**Inside mongosh:**
```javascript
use ecommerce
db.test.insertOne({name: "Test", timestamp: new Date()})
db.test.find()
```

**Verify:**
- [ ] Document inserted successfully
- [ ] Document retrieval works

### Restart MongoDB Pod and Verify Data Persists
```powershell
$POD = kubectl get pod -l app=mongodb -o jsonpath='{.items[0].metadata.name}'
kubectl delete pod $POD

# Wait for pod to restart
kubectl get pods -w

# Reconnect and check data
$POD = kubectl get pod -l app=mongodb -o jsonpath='{.items[0].metadata.name}'
kubectl exec -it $POD -- mongosh
```

**Inside mongosh:**
```javascript
use ecommerce
db.test.find()
```

**Verify:**
- [ ] Test document still exists after pod restart
- [ ] Proves persistence is working

---

## 🌐 External Access Setup (ngrok)

### Install ngrok
```powershell
choco install ngrok
```

**Verify:**
- [ ] Installation completes
- [ ] `ngrok --version` works

### Configure ngrok
```powershell
ngrok config add-authtoken YOUR_AUTH_TOKEN
```

**Verify:**
- [ ] Token is set (created account at ngrok.com)
- [ ] No errors

### Create Frontend Tunnel
```powershell
$IP = minikube ip
ngrok http http://$IP:30000
```

**Verify:**
- [ ] Tunnel starts successfully
- [ ] Shows forwarding URL: `https://xxxx-xxxx.ngrok.io`
- [ ] Can access URL in browser

### Create Backend Tunnel (New Terminal)
```powershell
$IP = minikube ip
ngrok http http://$IP:30001
```

**Verify:**
- [ ] Tunnel starts successfully
- [ ] Shows different forwarding URL: `https://yyyy-yyyy.ngrok.io`
- [ ] Can access URL in browser

### Create Dashboard Tunnel (New Terminal)
```powershell
# Terminal A: Start proxy
kubectl proxy --port=8001

# Terminal B: Start ngrok tunnel
ngrok http http://localhost:8001
```

**Verify:**
- [ ] Both commands run without errors
- [ ] ngrok shows forwarding URL: `https://zzzz-zzzz.ngrok.io`
- [ ] Can access dashboard via browser

### Document All URLs
```
Frontend:   https://xxxx-xxxx-xxxx.ngrok.io
Backend:    https://yyyy-yyyy-yyyy.ngrok.io
Dashboard:  https://zzzz-zzzz-zzzz.ngrok.io
```

**Verify:**
- [ ] Save all three URLs
- [ ] All URLs accessible in browser
- [ ] Keep terminals running

---

## 📝 Documentation Verification

### Check All Documentation Files Exist
```powershell
cd d:\Assm4
ls -Include "*.md" -Recurse | Select -ExpandProperty FullName
```

**Verify:**
- [ ] kubernetes/README.md (Comprehensive guide)
- [ ] kubernetes/QUICKREF.md (Quick reference)
- [ ] DEPLOYMENT_SUMMARY.md (Complete solution)
- [ ] ARCHITECTURE_DIAGRAMS.md (Visual diagrams)
- [ ] NGROK_SETUP_GUIDE.md (External exposure setup)

### Review Documentation Content

#### README.md
- [ ] Step-by-step deployment guide
- [ ] YAML file explanations
- [ ] Troubleshooting section
- [ ] Useful commands

#### QUICKREF.md
- [ ] Copy-paste commands
- [ ] Important ports table
- [ ] Monitoring commands
- [ ] Cleanup instructions

#### DEPLOYMENT_SUMMARY.md
- [ ] Overview of all files
- [ ] Complete step-by-step guide
- [ ] Architecture explanation
- [ ] File locations

#### ARCHITECTURE_DIAGRAMS.md
- [ ] ASCII diagrams
- [ ] Data flow diagrams
- [ ] Component relationships
- [ ] Request flow visualization

#### NGROK_SETUP_GUIDE.md
- [ ] Installation steps
- [ ] Account setup
- [ ] Three tunnel configuration
- [ ] Testing instructions

---

## ✅ Assignment Requirements Checklist

### Dockerfiles
- [ ] Dockerfile for web server (my-project/Dockerfile)
  - [ ] Multi-stage build
  - [ ] Build stage creates dist
  - [ ] Serve stage uses serve
  - [ ] Port 3000 exposed
  - [ ] Well-indented

- [ ] Dockerfile for backend (server/Dockerfile)
  - [ ] Single stage or multi-stage
  - [ ] Installs dependencies
  - [ ] Runs npm start
  - [ ] Port 3001 exposed
  - [ ] Health checks included
  - [ ] Well-indented

### YAML Files (Deployment + Service Pairs)

#### Web Server (Frontend)
- [ ] 06-frontend-deployment.yaml (Deployment)
- [ ] 07-frontend-service.yaml (Service - NodePort)
- [ ] Well-indented YAML format

#### Database (MongoDB)
- [ ] 02-mongodb-deployment.yaml (Deployment)
- [ ] 03-mongodb-service.yaml (Service - NodePort)
- [ ] 01-mongodb-pvc.yaml (PersistentVolumeClaim for persistence)
- [ ] Well-indented YAML format

#### Backend Server
- [ ] 04-backend-deployment.yaml (Deployment)
- [ ] 05-backend-service.yaml (Service - NodePort)
- [ ] Well-indented YAML format

### Persistent Storage
- [ ] PersistentVolumeClaim created (01-mongodb-pvc.yaml)
- [ ] PVC attached to MongoDB deployment
- [ ] 5Gi storage size
- [ ] Data survives pod restarts

### Services Configuration
- [ ] Web service type: NodePort
- [ ] Database service type: NodePort
- [ ] Both services accessible externally
- [ ] Port mappings correct

### HorizontalPodAutoscaler
- [ ] 08-backend-hpa.yaml created
- [ ] 09-frontend-hpa.yaml created (optional but provided)
- [ ] Min replicas: 2
- [ ] Max replicas: 5
- [ ] CPU threshold: 70%
- [ ] Memory threshold: 80%
- [ ] Scaling behaviors configured

### Deployment Environment
- [ ] minikube with --driver=docker
- [ ] All pods deployed successfully
- [ ] All services running
- [ ] HPA working (can scale 2-5 replicas)

### External Access
- [ ] Frontend accessible via ngrok tunnel
- [ ] Backend accessible via ngrok tunnel
- [ ] Dashboard accessible via ngrok tunnel
- [ ] All tunnels documented

### URLs for Submission
- [ ] Frontend ngrok URL: __________
- [ ] Backend ngrok URL: __________
- [ ] Dashboard ngrok URL: __________
- [ ] All URLs tested and working

---

## 🎓 Learning Outcomes Checklist

You should understand:

- [ ] **Docker:**
  - Multi-stage builds
  - Container images
  - Image tagging
  - Dockerfile syntax

- [ ] **Kubernetes:**
  - Deployments and Pods
  - ReplicaSets and scaling
  - Services (NodePort)
  - PersistentVolumes & PVC
  - HorizontalPodAutoscaler

- [ ] **minikube:**
  - Local cluster setup
  - Docker integration
  - Dashboard usage
  - kubectl interactions

- [ ] **Architecture:**
  - Application design patterns
  - Service discovery
  - Load balancing
  - Data persistence
  - Auto-scaling triggers

---

## 📋 Final Submission Checklist

Before final submission, verify:

- [ ] All 9 YAML files present in kubernetes/
- [ ] Both Dockerfiles present and correct
- [ ] All pods running and healthy
- [ ] All services exposing correctly
- [ ] HPA configured and working
- [ ] MongoDB persisting data
- [ ] Frontend accessible
- [ ] Backend API responding
- [ ] Dashboard accessible
- [ ] All ngrok tunnels active
- [ ] All three external URLs documented
- [ ] All documentation files complete
- [ ] No errors in pod logs
- [ ] All resources showing in dashboard

---

## 🚀 Congratulations!

You have successfully completed a production-ready Kubernetes deployment with:

✅ Containerized frontend (React/Vite)
✅ Containerized backend (Node.js/Express)
✅ Persistent database (MongoDB with 5Gi PVC)
✅ Automatic load balancing (Kubernetes Services)
✅ Automatic scaling (HorizontalPodAutoscaler)
✅ External access (ngrok tunnels)
✅ Monitoring & management (Kubernetes Dashboard)

**Your application is ready for evaluation!**
