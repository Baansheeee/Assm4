# KUBERNETES DEPLOYMENT - QUICK START CARD

## ⚡ 5-MINUTE QUICK START

### Prerequisites
- [ ] minikube installed
- [ ] Docker Desktop running
- [ ] PowerShell open
- [ ] In folder: `d:\Assm4\`

---

## 🚀 THE 6 COMMANDS

### Command 1: Start minikube
```powershell
minikube start --driver=docker
```
⏱️ Takes ~1 minute

### Command 2: Configure Docker
```powershell
minikube docker-env | Invoke-Expression
```
⏱️ Takes ~10 seconds

### Command 3: Build Backend
```powershell
cd server
docker build -t backend:latest .
cd ..
```
⏱️ Takes ~1 minute

### Command 4: Build Frontend
```powershell
cd my-project
docker build -t frontend:latest .
cd ..
```
⏱️ Takes ~1-2 minutes

### Command 5: Deploy Everything
```powershell
cd kubernetes
kubectl apply -f .
cd ..
```
⏱️ Takes ~10 seconds

### Command 6: Wait for Ready (watch terminal)
```powershell
kubectl get pods -w
```
Wait until all show "Running" ⏱️ Takes ~2-3 minutes

---

## ✅ VERIFY EVERYTHING

```powershell
# Get IP
$IP = minikube ip
Write-Host "Your IP: $IP"

# Check pods
kubectl get pods

# Check services
kubectl get svc

# Check HPA
kubectl get hpa
```

---

## 🌐 ACCESS YOUR APP

Replace `192.168.49.2` with your IP:

**Frontend:**
- Browser: `http://192.168.49.2:30000`

**Backend API:**
- Browser: `http://192.168.49.2:30001`

**Kubernetes Dashboard:**
```powershell
minikube dashboard
```

---

## 🌍 EXTERNAL ACCESS (ngrok)

### Terminal 1: Frontend
```powershell
$IP = minikube ip
ngrok http http://$IP:30000
```
**Save URL:** `https://xxxx-xxxx.ngrok.io`

### Terminal 2: Backend
```powershell
$IP = minikube ip
ngrok http http://$IP:30001
```
**Save URL:** `https://yyyy-yyyy.ngrok.io`

### Terminal 3: Dashboard
```powershell
# Terminal A
kubectl proxy --port=8001

# Terminal B (new terminal)
ngrok http http://localhost:8001
```
**Save URL:** `https://zzzz-zzzz.ngrok.io`

---

## 📋 3 URLS YOU NEED

```
Frontend:   https://xxxx-xxxx-xxxx.ngrok.io
Backend:    https://yyyy-yyyy-yyyy.ngrok.io
Dashboard:  https://zzzz-zzzz-zzzz.ngrok.io
```

---

## 🆘 SOMETHING WRONG?

| Problem | Solution |
|---------|----------|
| Pods not ready | Wait longer, check: `kubectl describe pod <name>` |
| Images not found | Check: `docker images` |
| Cannot access service | Check minikube IP: `minikube ip` |
| ngrok won't start | Install: `choco install ngrok` |
| MongoDB won't connect | Check: `kubectl logs -l app=mongodb` |

---

## 📊 WHAT TO EXPECT

**After 5-10 minutes, you should see:**
```
Frontend:       ✅ Running (2-5 replicas)
Backend:        ✅ Running (2-5 replicas)
MongoDB:        ✅ Running (1 replica)
Services:       ✅ All NodePort (ports 30000, 30001, 30017)
HPA:            ✅ Watching and ready to scale
PVC:            ✅ Mounted (5Gi)
```

---

## 💾 KEY FACTS

| What | Where | Port |
|------|-------|------|
| Frontend | Port 3000 | NodePort: 30000 |
| Backend | Port 3001 | NodePort: 30001 |
| MongoDB | Port 27017 | NodePort: 30017 |

---

## 📁 WHERE ARE MY FILES?

```
d:\Assm4\
├── kubernetes/              ← YAML files here
│   ├── 01-mongodb-pvc.yaml
│   ├── 02-mongodb-deployment.yaml
│   ├── 03-mongodb-service.yaml
│   ├── 04-backend-deployment.yaml
│   ├── 05-backend-service.yaml
│   ├── 06-frontend-deployment.yaml
│   ├── 07-frontend-service.yaml
│   ├── 08-backend-hpa.yaml
│   ├── 09-frontend-hpa.yaml
│   ├── README.md            ← FULL GUIDE
│   ├── QUICKREF.md
│   └── deploy.ps1           ← AUTOMATED
│
├── my-project/
│   └── Dockerfile           ← FRONTEND
│
├── server/
│   └── Dockerfile           ← BACKEND
│
├── INDEX.md                 ← START HERE
├── SOLUTION_SUMMARY.md
├── DEPLOYMENT_SUMMARY.md
├── ARCHITECTURE_DIAGRAMS.md
├── NGROK_SETUP_GUIDE.md
└── VERIFICATION_CHECKLIST.md
```

---

## 🎯 FINAL SUBMISSION

You'll submit:
1. ✅ All 9 YAML files (in kubernetes/)
2. ✅ Both Dockerfiles (in my-project/ and server/)
3. ✅ All 6 documentation files
4. ✅ Three ngrok URLs (frontend, backend, dashboard)
5. ✅ Proof pods are running (screenshot)

---

## ⏱️ TOTAL TIME

- minikube start: 1 min
- Build images: 3 min
- Deploy YAML: 1 min
- Wait for pods: 3 min
- Test access: 2 min
- Setup ngrok: 3 min
- **TOTAL: ~15-20 minutes**

---

## 🎓 YOU'LL LEARN

✅ Docker containerization
✅ Kubernetes deployments
✅ Persistent storage
✅ Auto-scaling (HPA)
✅ Load balancing (Services)
✅ External access (ngrok)

---

## ✨ BONUS COMMANDS

```powershell
# Watch pods scale in real-time
kubectl get pods -w

# See all resources
kubectl get all

# Pod logs
kubectl logs -f deployment/backend

# Resource usage
kubectl top pods

# Shell into pod
kubectl exec -it <pod-name> -- sh

# Port forward to local
kubectl port-forward svc/backend-service 3001:3001

# Delete everything
kubectl delete -f kubernetes/

# Stop minikube
minikube stop
```

---

## 🚀 READY? LET'S GO!

```powershell
# Copy & paste this:
minikube start --driver=docker
minikube docker-env | Invoke-Expression
cd server; docker build -t backend:latest .; cd ../my-project; docker build -t frontend:latest .; cd ../
cd kubernetes; kubectl apply -f .; cd ../
kubectl get pods -w
```

**Then:** Open browser → `http://192.168.49.2:30000`

**Dashboard:** `minikube dashboard`

---

**Need more details?** → Open `kubernetes/README.md`

**Everything working?** → Proceed to `NGROK_SETUP_GUIDE.md`

**Want to verify?** → Follow `VERIFICATION_CHECKLIST.md`

---

📚 **Full Documentation Index:** [INDEX.md](INDEX.md)
