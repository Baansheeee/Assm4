# External Exposure with ngrok - Complete Setup Guide

## 📌 Overview

ngrok creates secure tunnels to expose your local services to the internet. You'll expose:
1. **Frontend Application** - Main web interface
2. **Backend API** - API endpoints  
3. **Kubernetes Dashboard** - Monitoring and verification

---

## 🚀 Installation

### Windows (PowerShell as Admin)

#### Option 1: Using Chocolatey (Easiest)
```powershell
choco install ngrok
ngrok --version
```

#### Option 2: Manual Download
1. Visit https://ngrok.com/download
2. Download Windows zip
3. Extract to C:\Program Files\ngrok\
4. Add to PATH:
   - Right-click "This PC" → Properties
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Add `C:\Program Files\ngrok\` to PATH
5. Test:
   ```powershell
   ngrok --version
   ```

#### Option 3: Using Scoop
```powershell
scoop install ngrok
ngrok --version
```

### Mac
```bash
brew install ngrok
ngrok --version
```

### Linux
```bash
curl https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.zip | gunzip -c | unzip -
./ngrok --version
```

---

## 🔐 Setup ngrok Account

1. Visit https://ngrok.com
2. Click "Sign Up" (free account)
3. Create account and verify email
4. Dashboard → "Your Authtoken"
5. Copy your authtoken

### Configure ngrok (PowerShell)
```powershell
ngrok config add-authtoken YOUR_AUTH_TOKEN_HERE
```

Verify:
```powershell
# This should show your token is set
ngrok status
```

---

## 🌐 Setup Three ngrok Tunnels

After successful Kubernetes deployment, you'll have 3 active terminals running ngrok tunnels:

### Terminal 1: Frontend Tunnel

```powershell
# Get minikube IP
$MINIKUBE_IP = minikube ip
Write-Host "Minikube IP: $MINIKUBE_IP"

# Start frontend tunnel
ngrok http http://$MINIKUBE_IP:30000 --region=us
```

**What to look for:**
```
ngrok                                                                                            

Session Status                online                                                           
Account                       your-email@domain.com (Plan: Free)                              
Version                       3.x.x                                                            
Region                        United States (us)                                               
Forwarding                    https://xxxx-xxxx-xxxx-xxxx.ngrok.io -> http://192.168.49.2:30000
Forwarding                    http://xxxx-xxxx-xxxx-xxxx.ngrok.io -> http://192.168.49.2:30000 

Web Interface                 http://127.0.0.1:4040
```

**Save the Frontend URL:** `https://xxxx-xxxx-xxxx-xxxx.ngrok.io`

---

### Terminal 2: Backend Tunnel (Optional)

```powershell
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30001 --region=us
```

**Save the Backend URL:** `https://yyyy-yyyy-yyyy-yyyy.ngrok.io`

---

### Terminal 3: Dashboard Tunnel

First, proxy the Kubernetes dashboard:
```powershell
kubectl proxy --port=8001
```

Then in another terminal:
```powershell
ngrok http http://localhost:8001 --region=us
```

**What to look for:**
```
Forwarding                    https://zzzz-zzzz-zzzz-zzzz.ngrok.io -> http://localhost:8001
```

**Save the Dashboard URL:** `https://zzzz-zzzz-zzzz-zzzz.ngrok.io`

---

## 📋 All Tunnel URLs at a Glance

Create a text file with all three URLs:

```
KUBERNETES DEPLOYMENT - EXTERNAL ACCESS URLs
=============================================

Frontend Application:
https://xxxx-xxxx-xxxx-xxxx.ngrok.io

Backend API:
https://yyyy-yyyy-yyyy-yyyy.ngrok.io

Kubernetes Dashboard:
https://zzzz-zzzz-zzzz-zzzz.ngrok.io

Generated on: [Current Date & Time]
Valid for: 8 hours (free ngrok account)
```

---

## 🔗 Accessing via ngrok URLs

### Frontend Access
```
https://xxxx-xxxx-xxxx-xxxx.ngrok.io
```
- **Browser:** Opens React application
- **Shows:** Full e-commerce frontend
- **Works on:** Any device with internet access

### Backend API Access
```
https://yyyy-yyyy-yyyy-yyyy.ngrok.io/
https://yyyy-yyyy-yyyy-yyyy.ngrok.io/api/v1/product/get-products
https://yyyy-yyyy-yyyy-yyyy.ngrok.io/api/v1/auth/login
```
- **Postman:** Test API endpoints
- **cURL:** Run API calls
- **JavaScript:** Fetch calls from external apps

### Dashboard Access
```
https://zzzz-zzzz-zzzz-zzzz.ngrok.io
```
- **View:** Kubernetes Dashboard
- **See:** Pods, deployments, services
- **Monitor:** HPA scaling in real-time
- **Check:** Resource usage and health

---

## 💻 Terminal Setup

Recommended layout for all 4 terminals:

```
┌──────────────────────────────┬──────────────────────────────┐
│    Terminal 1                │      Terminal 2              │
│  ngrok Frontend Tunnel       │  ngrok Backend Tunnel        │
│  Running...                  │  Running...                  │
│  https://xxxx...             │  https://yyyy...             │
├──────────────────────────────┼──────────────────────────────┤
│    Terminal 3                │      Terminal 4              │
│  kubectl proxy + ngrok       │  kubectl get pods -w         │
│  Dashboard Tunnel            │  Monitor Pods                │
│  https://zzzz...             │  Watching...                 │
└──────────────────────────────┴──────────────────────────────┘
```

### Terminal 1 (Frontend ngrok)
```powershell
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30000 --region=us
# Keep running for duration of assignment
```

### Terminal 2 (Backend ngrok)
```powershell
$MINIKUBE_IP = minikube ip
ngrok http http://$MINIKUBE_IP:30001 --region=us
# Keep running for duration of assignment
```

### Terminal 3 (Dashboard proxy + ngrok)
```powershell
# First part: Start proxy
kubectl proxy --port=8001
# Let it run, then open Terminal 3b
```

### Terminal 3b (Dashboard ngrok - new terminal)
```powershell
# Wait for proxy to start first
ngrok http http://localhost:8001 --region=us
# Keep running for duration of assignment
```

### Terminal 4 (Optional monitoring)
```powershell
# Watch pods scale in real-time
kubectl get pods -w
```

---

## 🧪 Testing the Tunnels

### Test Frontend
```powershell
# Using curl
curl https://xxxx-xxxx-xxxx-xxxx.ngrok.io

# Should return HTML of React app
```

### Test Backend
```powershell
# Using curl
curl https://yyyy-yyyy-yyyy-yyyy.ngrok.io/

# Should return:
# "Hello, World from Elastic Beanstalk!"

# Or test API endpoint:
curl https://yyyy-yyyy-yyyy-yyyy.ngrok.io/api/v1/product/get-products \
  -X GET \
  -H "Content-Type: application/json"
```

### Test Dashboard
```
Open in browser: https://zzzz-zzzz-zzzz-zzzz.ngrok.io

Should show Kubernetes Dashboard with:
- Pods (all Running)
- Deployments (2-5 replicas each)
- Services (NodePort types)
- HPA status
```

---

## 📊 Monitoring Scaling via Dashboard

Access via ngrok Dashboard URL and:

1. **Left Menu → Pods**
   - See all running pods
   - Click pod for details (logs, events)

2. **Left Menu → Deployments**
   - See backend, frontend, mongodb
   - Check replica count (2-5)

3. **Left Menu → Services**
   - See all services (NodePort type)
   - Check port mappings

4. **Left Menu → Replica Sets**
   - See current replicas
   - Monitor scaling changes

---

## ⚙️ ngrok Features

### Web Interface
```
http://127.0.0.1:4040
```
View locally (not exposed):
- All tunnel traffic
- Request/response history
- Request details
- Replay requests

### Terminal Output
```powershell
# Shows in Terminal 1
Forwarding                    https://xxxx-xxxx-xxxx-xxxx.ngrok.io -> http://192.168.49.2:30000

# Every request shows:
POST /api/v1/product/get-products
Status: 200
Response Time: 45ms
```

---

## ⏰ Time Limits

### Free Plan
- Session duration: **8 hours**
- Tunnel duration: **8 hours**
- URLs change per restart
- Bandwidth: Reasonable limits

### Best Practices
1. Save all URLs before restart
2. Keep terminals open for entire evaluation period
3. Don't close tunnels during testing
4. Restart minikube in new shell if needed

### When URL Changes
```powershell
# If ngrok disconnects, URLs change
# Get new URLs from ngrok output
# Update submission/documentation
```

---

## 🔒 Security Notes

### ngrok Limitations
- URLs are public during tunnel existence
- Anyone with URL can access your services
- Authentication not enabled in this setup
- Only use for assignment evaluation

### For Production
```yaml
# Add authentication to your app
authentication: "your-password"
# Or use OAuth / JWT tokens
```

---

## 🆘 Troubleshooting

### "ngrok not found"
```powershell
# Add to PATH and restart PowerShell
$env:Path += ";C:\Program Files\ngrok"

# Or reinstall
choco uninstall ngrok
choco install ngrok
```

### "Failed to start tunnel"
```powershell
# Check if minikube is running
minikube status

# Check if port is correct
$MINIKUBE_IP = minikube ip
Write-Host $MINIKUBE_IP:30000

# Try simpler region
ngrok http http://192.168.49.2:30000 --region=eu
```

### "Authtoken required"
```powershell
# Set your authtoken
ngrok config add-authtoken YOUR_TOKEN

# Or inline
ngrok http http://192.168.49.2:30000 --authtoken YOUR_TOKEN
```

### "Connection refused"
```powershell
# Make sure minikube services are running
kubectl get svc

# Check pods are running
kubectl get pods

# Verify ports
kubectl describe svc frontend-service
kubectl describe svc backend-service
```

### URLs keep changing
```powershell
# Free plan generates new URL per restart
# Paid ngrok plan: Static URLs
# For assignment: Save URL each time, update documentation
```

---

## 📝 Submission Checklist

Before submitting, verify:

- ✅ Frontend ngrok URL working: `https://xxxx...`
- ✅ Backend ngrok URL working: `https://yyyy...`
- ✅ Dashboard ngrok URL working: `https://zzzz...`
- ✅ All pods show "Running" in dashboard
- ✅ All services show correct NodePorts
- ✅ HPA shows 2-5 replicas per service
- ✅ Can navigate frontend application
- ✅ Can make API calls to backend
- ✅ Can view Kubernetes Dashboard
- ✅ All URLs documented in submission
- ✅ All terminals running (don't close)

---

## 🎯 URLs for Assignment Submission

```markdown
# Kubernetes Deployment - External Access URLs

## Frontend Application
**URL:** https://xxxx-xxxx-xxxx-xxxx.ngrok.io
**Description:** Main e-commerce web interface
**Access:** Any web browser

## Backend API Server
**URL:** https://yyyy-yyyy-yyyy-yyyy.ngrok.io
**Description:** Express.js REST API endpoints
**Access:** Curl, Postman, or API calls

## Kubernetes Dashboard
**URL:** https://zzzz-zzzz-zzzz-zzzz.ngrok.io
**Description:** Kubernetes cluster monitoring and resource viewing
**Access:** Web browser, shows real-time HPA scaling

## Kubernetes Cluster Info
- **Cluster:** minikube with docker driver
- **Ingress Type:** NodePort services
- **Auto-scaling:** HPA enabled on frontend and backend
- **Persistent Storage:** MongoDB with 5Gi PVC
- **Database:** MongoDB 7.0
- **Status:** All pods running and healthy

## File Locations
- **Dockerfiles:** server/Dockerfile, my-project/Dockerfile
- **YAML Manifests:** kubernetes/ directory
- **Documentation:** kubernetes/README.md, DEPLOYMENT_SUMMARY.md

## Deployment Date
[Current Date & Time]

## Notes
- All tunnels must remain active during evaluation
- URLs valid for 8 hours (free ngrok account)
- Frontend accessible on port 30000
- Backend accessible on port 30001
- MongoDB accessible on port 30017
```

---

## 📚 Additional Resources

- **ngrok Documentation:** https://ngrok.com/docs
- **Kubernetes Dashboard:** Built-in via minikube
- **Minikube Documentation:** https://minikube.sigs.k8s.io/
- **Kubectl Documentation:** https://kubernetes.io/docs/reference/kubectl/

---

**Your application is now accessible globally via secure ngrok tunnels!**

Remember to keep all terminals running during the evaluation period.
