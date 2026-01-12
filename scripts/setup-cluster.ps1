# PowerShell script for complete cluster setup
param(
    [switch]$SkipTerraform,
    [switch]$SkipAnsible
)

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Kubernetes Cluster Setup Script" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

function Check-Prerequisites {
    Write-Host "Checking prerequisites..." -ForegroundColor Yellow
    
    $missing = @()
    
    if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
        $missing += "terraform"
    }
    if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
        $missing += "kubectl"
    }
    if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
        $missing += "kind"
    }
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        $missing += "docker"
    }
    if (-not (Get-Command ansible -ErrorAction SilentlyContinue)) {
        $missing += "ansible"
    }
    
    if ($missing.Count -gt 0) {
        Write-Host "Missing tools: $($missing -join ', ')" -ForegroundColor Red
        Write-Host "Please install missing tools before proceeding." -ForegroundColor Red
        exit 1
    }
    
    Write-Host "All prerequisites met!" -ForegroundColor Green
}

function Main {
    Check-Prerequisites
    
    if (-not $SkipTerraform) {
        Write-Host "Step 1: Running Terraform..." -ForegroundColor Yellow
        Set-Location terraform
        terraform init
        terraform plan
        $confirm = Read-Host "Apply Terraform changes? (y/n)"
        if ($confirm -eq 'y') {
            terraform apply -auto-approve
        }
        Set-Location ..
    }
    
    Write-Host "Step 2: Creating Kubernetes cluster..." -ForegroundColor Yellow
    if (Test-Path "scripts\create-kind-cluster.ps1") {
        & "scripts\create-kind-cluster.ps1"
    }
    
    Write-Host "Step 3: Waiting for cluster to be ready..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    kubectl wait --for=condition=Ready nodes --all --timeout=300s
    
    if (-not $SkipAnsible) {
        Write-Host "Step 4: Running Ansible playbooks..." -ForegroundColor Yellow
        Set-Location ansible
        ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
        ansible-playbook -i inventory/hosts playbooks/security-hardening.yml
        Set-Location ..
    }
    
    Write-Host "Step 5: Deploying monitoring..." -ForegroundColor Yellow
    kubectl apply -f kubernetes/monitoring/
    
    Write-Host "Step 6: Deploying application..." -ForegroundColor Yellow
    kubectl apply -f kubernetes/apps/
    
    Write-Host "Step 7: Applying security policies..." -ForegroundColor Yellow
    kubectl apply -f kubernetes/security/
    
    Write-Host "=========================================" -ForegroundColor Green
    Write-Host "Setup completed successfully!" -ForegroundColor Green
    Write-Host "=========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Check cluster status: kubectl get nodes"
    Write-Host "2. Check pods: kubectl get pods --all-namespaces"
    Write-Host "3. Access Grafana: kubectl port-forward -n monitoring service/grafana 3000:3000"
    Write-Host "4. Access Prometheus: kubectl port-forward -n monitoring service/prometheus-server 9090:9090"
}

Main
