# Quick Reference - Kubernetes Deployment Commands

## 🚀 QUICK START (Copy & Paste)

### 1. Start minikube
```powershell
minikube start --driver=docker
```

### 2. Configure Docker environment
```powershell
minikube docker-env | Invoke-Expression
```

### 3. Build images
```powershell
cd server
docker build -t backend:latest .
cd ../my-project
docker build -t frontend:latest .
cd ../
```

### 4. Deploy to Kubernetes
```powershell
cd kubernetes
kubectl apply -f .
cd ../
```

### 5. Wait for pods (2-3 minutes)
```powershell
kubectl get pods -w
```

### 6. Get minikube IP
```powershell
minikube ip
```

### 7. Access your app
```
Frontend:  http://<MINIKUBE_IP>:30000
Backend:   http://<MINIKUBE_IP>:30001
MongoDB:   <MINIKUBE_IP>:30017
```

### 8. View Dashboard
```powershell
minikube dashboard
```

---

## 📊 IMPORTANT PORTS

| Service  | Port  | NodePort | URL                        |
|----------|-------|----------|----------------------------|
| Frontend | 3000  | 30000    | http://MINIKUBE_IP:30000   |
| Backend  | 3001  | 30001    | http://MINIKUBE_IP:30001   |
| MongoDB  | 27017 | 30017    | MINIKUBE_IP:30017          |

---

## 🔍 MONITORING COMMANDS

```powershell
# List all pods
kubectl get pods

# List all services
kubectl get svc

# List all deployments
kubectl get deployments

# Check HPA status
kubectl get hpa

# Watch pods (real-time)
kubectl get pods -w

# Check resource usage
kubectl top pods
kubectl top nodes
```

---

## 📝 LOGS & DEBUGGING

```powershell
# Get pod logs
kubectl logs -f deployment/backend
kubectl logs -f deployment/frontend
kubectl logs -f deployment/mongodb

# Describe pod
kubectl describe pod <pod-name>

# Connect to pod shell
kubectl exec -it <pod-name> -- sh

# Port forward
kubectl port-forward svc/backend-service 3001:3001
```

---

## 🔄 AUTO-SCALING INFO

### Current HPA Settings:
- **Min Replicas:** 2
- **Max Replicas:** 5
- **CPU Target:** 70% utilization
- **Memory Target:** 80% utilization

### View HPA Details:
```powershell
kubectl describe hpa backend-hpa
kubectl describe hpa frontend-hpa
```

### Watch HPA Scaling:
```powershell
kubectl get hpa -w
```

---

## 💾 PERSISTENT STORAGE

### MongoDB PVC (5Gi):
```powershell
# Check PVC status
kubectl get pvc

# Check PVC details
kubectl describe pvc mongodb-pvc

# Check disk usage inside pod
kubectl exec -it <mongodb-pod> -- du -sh /data/db
```

---

## 🛠️ USEFUL YAML STRUCTURE REFERENCE

### Deployment with HPA Example:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
spec:
  replicas: 2
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: backend
        image: backend:latest
        ports:
        - containerPort: 3001
---
apiVersion: v1
kind: Service
metadata:
  name: backend-service
spec:
  type: NodePort
  selector:
    app: backend
  ports:
  - port: 3001
    targetPort: 3001
    nodePort: 30001
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: backend-hpa
spec:
  scaleTargetRef:
    kind: Deployment
    name: backend
  minReplicas: 2
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

---

## 🧹 CLEANUP

```powershell
# Delete all resources
kubectl delete -f kubernetes/

# Or individual delete
kubectl delete deployment backend frontend mongodb
kubectl delete service backend-service frontend-service mongodb-service
kubectl delete pvc mongodb-pvc
kubectl delete hpa backend-hpa frontend-hpa

# Stop minikube
minikube stop

# Delete minikube cluster
minikube delete
```

---

## ⚡ TROUBLESHOOTING

### Pod not starting?
```powershell
# Check pod events
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

### Images not found?
```powershell
# Verify Docker environment is set
minikube docker-env | Invoke-Expression

# List images in minikube
docker images

# Rebuild
docker build -t backend:latest server/
docker build -t frontend:latest my-project/
```

### Service not accessible?
```powershell
# Check service
kubectl describe svc backend-service

# Port forward as alternative
kubectl port-forward svc/backend-service 3001:3001
# Then access: http://localhost:3001
```

### MongoDB connection issues?
```powershell
# Connect to MongoDB pod
kubectl exec -it <mongodb-pod> -- mongosh

# Inside mongosh:
> show databases
> use ecommerce
> db.adminCommand('ping')
```

### HPA not scaling?
```powershell
# Check HPA status
kubectl describe hpa backend-hpa

# Check metrics
kubectl top pods

# Note: Metrics server takes ~1 minute to start collecting data
```

---

## 📌 KEY FILES CREATED

```
Dockerfiles:
  - server/Dockerfile          (Backend Node.js app)
  - my-project/Dockerfile      (Frontend React/Vite app)

YAML Files:
  - 01-mongodb-pvc.yaml        (MongoDB persistent storage)
  - 02-mongodb-deployment.yaml (MongoDB container)
  - 03-mongodb-service.yaml    (MongoDB exposure)
  - 04-backend-deployment.yaml (Backend container)
  - 05-backend-service.yaml    (Backend exposure)
  - 06-frontend-deployment.yaml (Frontend container)
  - 07-frontend-service.yaml   (Frontend exposure)
  - 08-backend-hpa.yaml        (Backend auto-scaler)
  - 09-frontend-hpa.yaml       (Frontend auto-scaler)

Scripts:
  - deploy.sh                  (Linux/Mac deployment)
  - deploy.ps1                 (Windows PowerShell deployment)
  - QUICKREF.md               (This file)
```

---

## 🎯 ASSIGNMENT CHECKLIST

- ✅ Dockerfile for Web server with bundled code
- ✅ Dockerfile for Database (not needed - using official mongo image)
- ✅ Deployment + Service pair for Web server
- ✅ Deployment + Service pair for Database
- ✅ PersistentVolumeClaim for Database persistence
- ✅ NodePort Service for Web server
- ✅ NodePort Service for Database
- ✅ HorizontalPodAutoscaler for Web server
- ✅ All files properly indented YAML
- ✅ Deployment on local minikube with --driver=docker
- ✅ Dashboard access available via `minikube dashboard`
- ✅ External exposure ready (ngrok tunnels)

---

## 📚 RESOURCE DEFINITIONS

### Frontend Deployment Pod Resources:
- Request: 128Mi memory, 100m CPU
- Limit: 256Mi memory, 500m CPU

### Backend Deployment Pod Resources:
- Request: 128Mi memory, 100m CPU
- Limit: 256Mi memory, 500m CPU

### MongoDB Pod Resources:
- Request: 256Mi memory, 100m CPU
- Limit: 512Mi memory, 500m CPU

### Persistent Storage:
- MongoDB PVC: 5Gi

---

## 🔗 EXTERNAL EXPOSURE (ngrok)

After successful deployment:

```powershell
# Terminal 1: Expose Frontend
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30000

# Terminal 2: Expose Backend
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30001

# Terminal 3: Expose Dashboard
kubectl proxy --port=8001
ngrok http http://localhost:8001
```

Save the ngrok URLs for submission.

---

**Last Updated:** December 2025
**Kubernetes Version:** Compatible with 1.24+
**minikube Version:** Compatible with v1.30+
