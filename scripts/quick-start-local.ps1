# Quick Start Script for Local Testing
# This script will guide you through running the application locally

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Local Testing Quick Start" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

$missing = @()

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "[X] Docker not found" -ForegroundColor Red
    $missing += "Docker Desktop"
} else {
    Write-Host "[OK] Docker found" -ForegroundColor Green
    # Check if Docker is running
    try {
        docker ps | Out-Null
        Write-Host "[OK] Docker is running" -ForegroundColor Green
    } catch {
        Write-Host "[X] Docker is not running. Please start Docker Desktop!" -ForegroundColor Red
        Write-Host "  Starting Docker Desktop..." -ForegroundColor Yellow
        Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe" -ErrorAction SilentlyContinue
        Write-Host "  Please wait for Docker to start, then run this script again." -ForegroundColor Yellow
        exit 1
    }
}

if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "[X] kubectl not found" -ForegroundColor Red
    $missing += "kubectl"
} else {
    Write-Host "[OK] kubectl found" -ForegroundColor Green
}

if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Host "[X] Terraform not found" -ForegroundColor Red
    $missing += "Terraform"
} else {
    Write-Host "[OK] Terraform found" -ForegroundColor Green
}

if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
    Write-Host "[X] Kind not found" -ForegroundColor Red
    $missing += "Kind"
} else {
    Write-Host "[OK] Kind found" -ForegroundColor Green
}

if (-not (Get-Command ansible -ErrorAction SilentlyContinue)) {
    Write-Host "[X] Ansible not found" -ForegroundColor Red
    $missing += "Ansible"
} else {
    Write-Host "[OK] Ansible found" -ForegroundColor Green
}

if ($missing.Count -gt 0) {
    Write-Host ""
    Write-Host "Missing tools: $($missing -join ', ')" -ForegroundColor Red
    Write-Host ""
    Write-Host "To install missing tools, run as Administrator:" -ForegroundColor Yellow
    Write-Host "  choco install terraform kubernetes-cli kind docker-desktop python3 -y" -ForegroundColor Cyan
    Write-Host "  pip install ansible ansible-lint kubernetes PyYAML" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Note: kubectl package name is 'kubernetes-cli' in Chocolatey" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Or follow the installation guide in LOCAL_TESTING.md" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "All prerequisites met! Continuing with setup..." -ForegroundColor Green
Write-Host ""

# Step 1: Initialize Terraform
Write-Host "Step 1: Initializing Terraform..." -ForegroundColor Yellow
Set-Location terraform
if (-not (Test-Path ".terraform")) {
    terraform init
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Terraform init failed!" -ForegroundColor Red
        Set-Location ..
        exit 1
    }
}
Set-Location ..

# Step 2: Generate cluster config
Write-Host ""
Write-Host "Step 2: Generating cluster configuration..." -ForegroundColor Yellow
Set-Location terraform
terraform apply -auto-approve
if ($LASTEXITCODE -ne 0) {
    Write-Host "Terraform apply failed!" -ForegroundColor Red
    Set-Location ..
    exit 1
}
Set-Location ..

# Step 3: Check if cluster exists
Write-Host ""
Write-Host "Step 3: Checking for existing cluster..." -ForegroundColor Yellow
$existingCluster = kind get clusters 2>$null | Select-String "k8s-cluster"
if ($existingCluster) {
    Write-Host "Cluster 'k8s-cluster' already exists." -ForegroundColor Yellow
    $answer = Read-Host "Delete and recreate? (y/n)"
    if ($answer -eq 'y') {
        kind delete cluster --name k8s-cluster
        Write-Host "Creating new cluster..." -ForegroundColor Yellow
        if (Test-Path "scripts\create-kind-cluster.ps1") {
            & "scripts\create-kind-cluster.ps1"
        }
    } else {
        Write-Host "Using existing cluster..." -ForegroundColor Green
    }
} else {
    Write-Host "Creating new cluster..." -ForegroundColor Yellow
    if (Test-Path "scripts\create-kind-cluster.ps1") {
        & "scripts\create-kind-cluster.ps1"
    }
}

# Step 4: Verify cluster
Write-Host ""
Write-Host "Step 4: Verifying cluster..." -ForegroundColor Yellow
Start-Sleep -Seconds 5
kubectl wait --for=condition=Ready nodes --all --timeout=300s 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Cluster is ready!" -ForegroundColor Green
    kubectl get nodes
} else {
    Write-Host "[X] Cluster not ready. Please check manually." -ForegroundColor Red
}

# Step 5: Setup with Ansible
Write-Host ""
Write-Host "Step 5: Running Ansible playbooks..." -ForegroundColor Yellow
Set-Location ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
Set-Location ..

# Step 6: Deploy resources
Write-Host ""
Write-Host "Step 6: Deploying Kubernetes resources..." -ForegroundColor Yellow

Write-Host "  Deploying namespaces..." -ForegroundColor Cyan
kubectl apply -f kubernetes/namespace/ --ignore-not-found=true

Write-Host "  Deploying monitoring stack..." -ForegroundColor Cyan
kubectl apply -f kubernetes/monitoring/ --ignore-not-found=true

Write-Host "  Deploying application..." -ForegroundColor Cyan
kubectl apply -f kubernetes/apps/ --ignore-not-found=true

Write-Host "  Deploying security policies..." -ForegroundColor Cyan
kubectl apply -f kubernetes/security/ --ignore-not-found=true

# Step 7: Wait for deployments
Write-Host ""
Write-Host "Step 7: Waiting for deployments to be ready..." -ForegroundColor Yellow
Write-Host "  This may take 1-2 minutes..." -ForegroundColor Cyan

Start-Sleep -Seconds 10

$maxAttempts = 30
$attempt = 0
do {
    Start-Sleep -Seconds 5
    try {
        $pods = kubectl get pods -n apps -o json 2>$null | ConvertFrom-Json
        $readyPods = ($pods.items | Where-Object { $_.status.phase -eq "Running" }).Count
        $totalPods = $pods.items.Count
        Write-Host "  Apps: $readyPods/$totalPods pods ready" -ForegroundColor Cyan
        
        $monPods = kubectl get pods -n monitoring -o json 2>$null | ConvertFrom-Json
        $readyMonPods = ($monPods.items | Where-Object { $_.status.phase -eq "Running" }).Count
        $totalMonPods = $monPods.items.Count
        Write-Host "  Monitoring: $readyMonPods/$totalMonPods pods ready" -ForegroundColor Cyan
        
        $attempt++
        if ($attempt -ge $maxAttempts) {
            Write-Host "  Timeout waiting for pods. Check manually with: kubectl get pods --all-namespaces" -ForegroundColor Yellow
            break
        }
    } catch {
        Write-Host "  Waiting for pods to initialize..." -ForegroundColor Yellow
        $attempt++
        if ($attempt -ge $maxAttempts) {
            break
        }
    }
} while ($attempt -lt $maxAttempts)

# Final summary
Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "To access your services:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. API Rate Limiter:" -ForegroundColor Yellow
Write-Host "   kubectl port-forward -n apps service/api-rate-limiter 8080:80" -ForegroundColor White
Write-Host "   Then open: http://localhost:8080" -ForegroundColor White
Write-Host ""
Write-Host "2. Grafana Dashboard:" -ForegroundColor Yellow
Write-Host "   kubectl port-forward -n monitoring service/grafana 3000:3000" -ForegroundColor White
Write-Host "   Then open: http://localhost:3000 (admin/admin)" -ForegroundColor White
Write-Host ""
Write-Host "3. Prometheus:" -ForegroundColor Yellow
Write-Host "   kubectl port-forward -n monitoring service/prometheus-server 9090:9090" -ForegroundColor White
Write-Host "   Then open: http://localhost:9090" -ForegroundColor White
Write-Host ""
Write-Host "To check status:" -ForegroundColor Cyan
Write-Host "   kubectl get pods --all-namespaces" -ForegroundColor White
Write-Host ""
Write-Host "For detailed instructions, see: LOCAL_TESTING.md" -ForegroundColor Cyan
