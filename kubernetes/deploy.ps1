# Complete Kubernetes Deployment Script for Windows PowerShell
# For MERN E-Commerce Application on minikube with Docker driver

$ErrorActionPreference = "Stop"

# Color codes
$colors = @{
    'Red'    = [ConsoleColor]::Red
    'Green'  = [ConsoleColor]::Green
    'Yellow' = [ConsoleColor]::Yellow
}

function Write-Message {
    param(
        [string]$Message,
        [string]$Type = "Info"
    )
    
    switch($Type) {
        "Success" { Write-Host $Message -ForegroundColor Green }
        "Warning" { Write-Host $Message -ForegroundColor Yellow }
        "Error"   { Write-Host $Message -ForegroundColor Red }
        default   { Write-Host $Message }
    }
}

Write-Message "==========================================" "Warning"
Write-Message "Kubernetes Deployment Script for Windows" "Warning"
Write-Message "==========================================" "Warning"
Write-Host ""

try {
    # Step 1: Verify minikube is running
    Write-Message "Step 1: Checking minikube status..." "Warning"
    
    if (!(Get-Command minikube -ErrorAction SilentlyContinue)) {
        Write-Message "minikube not found! Please install minikube first." "Error"
        exit 1
    }
    
    $status = minikube status
    if ($status -notmatch "Running") {
        Write-Message "Starting minikube..." "Warning"
        minikube start --driver=docker
        if ($LASTEXITCODE -ne 0) {
            Write-Message "Failed to start minikube" "Error"
            exit 1
        }
    } else {
        Write-Message "minikube is already running" "Success"
    }
    
    # Step 2: Configure Docker to use minikube's Docker daemon
    Write-Message "Step 2: Configuring Docker for minikube..." "Warning"
    $env = & minikube docker-env
    Invoke-Expression $env
    Write-Message "Docker environment configured" "Success"
    
    # Step 3: Build Docker images
    Write-Message "Step 3: Building Docker images..." "Warning"
    
    Write-Message "Building backend image..." "Warning"
    Push-Location ../server
    docker build -t backend:latest .
    if ($LASTEXITCODE -ne 0) {
        Write-Message "Failed to build backend image" "Error"
        Pop-Location
        exit 1
    }
    Pop-Location
    Write-Message "✓ Backend image built" "Success"
    
    Write-Message "Building frontend image..." "Warning"
    Push-Location my-project
    docker build -t frontend:latest .
    if ($LASTEXITCODE -ne 0) {
        Write-Message "Failed to build frontend image" "Error"
        Pop-Location
        exit 1
    }
    Pop-Location
    Write-Message "✓ Frontend image built" "Success"
    
    Write-Message "Docker images built successfully!" "Success"
    Write-Host ""
    
    # Step 4: Apply Kubernetes manifests
    Write-Message "Step 4: Applying Kubernetes manifests..." "Warning"
    
    $manifests = @(
        "01-mongodb-pvc.yaml",
        "02-mongodb-deployment.yaml",
        "03-mongodb-service.yaml",
        "04-backend-deployment.yaml",
        "05-backend-service.yaml",
        "06-frontend-deployment.yaml",
        "07-frontend-service.yaml",
        "08-backend-hpa.yaml",
        "09-frontend-hpa.yaml"
    )
    
    foreach ($manifest in $manifests) {
        Write-Message "Applying $manifest..." "Warning"
        kubectl apply -f "kubernetes\$manifest"
        if ($LASTEXITCODE -ne 0) {
            Write-Message "Failed to apply $manifest" "Error"
            exit 1
        }
        Write-Message "✓ $manifest applied" "Success"
    }
    
    Write-Host ""
    
    # Step 5: Wait for pods to be ready
    Write-Message "Step 5: Waiting for pods to be ready..." "Warning"
    Start-Sleep -Seconds 10
    
    Write-Message "Waiting for MongoDB pod..." "Warning"
    kubectl wait --for=condition=ready pod -l app=mongodb --timeout=300s
    Write-Message "✓ MongoDB pod is ready" "Success"
    
    Start-Sleep -Seconds 5
    Write-Message "Waiting for backend pods..." "Warning"
    kubectl wait --for=condition=ready pod -l app=backend --timeout=300s
    Write-Message "✓ Backend pods are ready" "Success"
    
    Start-Sleep -Seconds 5
    Write-Message "Waiting for frontend pods..." "Warning"
    kubectl wait --for=condition=ready pod -l app=frontend --timeout=300s
    Write-Message "✓ Frontend pods are ready" "Success"
    
    Write-Host ""
    
    # Step 6: Get service information
    Write-Message "Step 6: Getting service information..." "Warning"
    $MinikubeIP = & minikube ip
    
    Write-Host ""
    Write-Message "==========================================" "Success"
    Write-Message "Deployment Complete!" "Success"
    Write-Message "==========================================" "Success"
    Write-Host "Minikube IP: $MinikubeIP"
    Write-Host ""
    Write-Host "Access your services:"
    Write-Message "Frontend:  http://$($MinikubeIP):30000" "Yellow"
    Write-Message "Backend:   http://$($MinikubeIP):30001" "Yellow"
    Write-Message "MongoDB:   $($MinikubeIP):30017" "Yellow"
    Write-Host ""
    Write-Host "View Kubernetes Dashboard:"
    Write-Message "minikube dashboard" "Yellow"
    Write-Message "==========================================" "Success"
    Write-Host ""
    
    Write-Message "Checking pod status..." "Warning"
    kubectl get pods -o wide
    Write-Host ""
    
    Write-Message "Checking service status..." "Warning"
    kubectl get svc
    Write-Host ""
    
    Write-Message "Checking HPA status..." "Warning"
    kubectl get hpa
    Write-Host ""
    
    Write-Message "All resources deployed successfully!" "Success"
    Write-Message "Your application is ready to use!" "Success"
    
} catch {
    Write-Message "Error occurred: $_" "Error"
    exit 1
}
