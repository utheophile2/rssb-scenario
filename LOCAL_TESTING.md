# Local Testing Guide

This guide will help you run and test the entire application locally on your Windows machine.

## Prerequisites Check

First, let's verify you have all required tools installed:

```powershell
# Check Docker
docker --version

# Check kubectl
kubectl version --client

# Check Terraform
terraform version

# Check Kind
kind version

# Check Ansible
ansible --version
```

### Install Missing Tools

If any tool is missing, install them:

```powershell
# Install via Chocolatey (run PowerShell as Administrator)
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install all tools
choco install terraform kubectl kind docker-desktop python3 -y

# Install Ansible
pip install ansible ansible-lint kubernetes PyYAML
```

**Important:** Make sure Docker Desktop is **running** before proceeding!

## Step-by-Step Local Testing

### Step 1: Navigate to Project Directory

```powershell
cd "C:\Users\User\Desktop\Terrafom pr"
```

### Step 2: Initialize Terraform

```powershell
cd terraform
terraform init
```

This will download the required Terraform providers.

### Step 3: Generate Cluster Configuration

```powershell
terraform plan
terraform apply
```

When prompted, type `yes` to apply changes. This will:
- Generate cluster configuration files
- Create the cluster creation scripts

### Step 4: Create the Kubernetes Cluster (Kind)

```powershell
cd ..
.\scripts\create-kind-cluster.ps1
```

This will create a local Kubernetes cluster using Kind (Docker containers).

**Wait for:** The script to show "Kind cluster created successfully!"

### Step 5: Verify Cluster is Running

```powershell
kubectl get nodes
```

You should see output like:
```
NAME                              STATUS   ROLES           AGE   VERSION
k8s-cluster-control-plane         Ready    control-plane   2m    v1.28.0
k8s-cluster-worker                Ready    <none>          2m    v1.28.0
```

### Step 6: Set Up Cluster with Ansible

```powershell
cd ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
cd ..
```

This creates namespaces and prepares the cluster.

### Step 7: Deploy Monitoring Stack

```powershell
# Deploy Prometheus
kubectl apply -f kubernetes/monitoring/namespace.yaml
kubectl apply -f kubernetes/monitoring/prometheus-serviceaccount.yaml
kubectl apply -f kubernetes/monitoring/prometheus-configmap.yaml
kubectl apply -f kubernetes/monitoring/prometheus-deployment.yaml
kubectl apply -f kubernetes/monitoring/prometheus-service.yaml

# Deploy Grafana
kubectl apply -f kubernetes/monitoring/grafana-configmap.yaml
kubectl apply -f kubernetes/monitoring/grafana-secret.yaml
kubectl apply -f kubernetes/monitoring/grafana-deployment.yaml
kubectl apply -f kubernetes/monitoring/grafana-service.yaml

# Deploy Node Exporter
kubectl apply -f kubernetes/monitoring/node-exporter-daemonset.yaml
```

Wait for pods to be ready (this may take 1-2 minutes):

```powershell
kubectl get pods -n monitoring -w
```

Press `Ctrl+C` when all pods show `Running` status.

### Step 8: Deploy the API Rate Limiter Application

```powershell
# Create apps namespace
kubectl apply -f kubernetes/namespace/apps-namespace.yaml

# Deploy the application
kubectl apply -f kubernetes/apps/api-rate-limiter-configmap.yaml
kubectl apply -f kubernetes/apps/api-rate-limiter-deployment.yaml
kubectl apply -f kubernetes/apps/api-rate-limiter-service.yaml
kubectl apply -f kubernetes/apps/api-rate-limiter-hpa.yaml
kubectl apply -f kubernetes/apps/api-rate-limiter-network-policy.yaml
```

Wait for deployment:

```powershell
kubectl get pods -n apps -w
```

Press `Ctrl+C` when pods show `Running` status.

### Step 9: Verify Everything is Running

Run the verification script:

```powershell
.\scripts\verify-setup.ps1
```

Or manually check:

```powershell
# Check all pods
kubectl get pods --all-namespaces

# Check services
kubectl get services --all-namespaces

# Check deployments
kubectl get deployments --all-namespaces
```

### Step 10: Access the Application

#### Option A: Using Port Forwarding (Recommended)

**1. Test API Rate Limiter:**

Open a new PowerShell window:

```powershell
kubectl port-forward -n apps service/api-rate-limiter 8080:80
```

Keep this window open. In another terminal or browser, test:

```powershell
# Test basic endpoint
curl http://localhost:8080

# Test API endpoint
curl http://localhost:8080/api

# Test health endpoint
curl http://localhost:8080/health
```

Or open in browser: `http://localhost:8080`

**2. Access Grafana Dashboard:**

Open another PowerShell window:

```powershell
kubectl port-forward -n monitoring service/grafana 3000:3000
```

Open browser: `http://localhost:3000`
- Username: `admin`
- Password: `admin`

**3. Access Prometheus:**

Open another PowerShell window:

```powershell
kubectl port-forward -n monitoring service/prometheus-server 9090:9090
```

Open browser: `http://localhost:9090`

#### Option B: Using NodePort (Alternative)

Grafana is already exposed on NodePort 30000:

```powershell
# Get the cluster IP (usually 127.0.0.1 or localhost)
# Access Grafana at: http://localhost:30000
```

## Testing the Application

### Test 1: Basic Functionality

```powershell
# In a PowerShell window (without port-forward)
kubectl run -it --rm test-pod --image=curlimages/curl --restart=Never -- sh

# Inside the pod:
curl http://api-rate-limiter.apps.svc.cluster.local/
curl http://api-rate-limiter.apps.svc.cluster.local/health
curl http://api-rate-limiter.apps.svc.cluster.local/api

# Exit the pod
exit
```

### Test 2: Rate Limiting

```powershell
# Send multiple requests rapidly
1..150 | ForEach-Object { curl http://localhost:8080/api }
```

You should see rate limiting responses after exceeding the limit (100 requests/minute).

### Test 3: Check Metrics in Prometheus

1. Open Prometheus: `http://localhost:9090`
2. Go to Status → Targets
3. Verify all targets are "UP"
4. Query metrics like:
   - `up` - Shows which targets are up
   - `kube_pod_info` - Pod information
   - `container_cpu_usage_seconds_total` - CPU usage

### Test 4: Check Grafana Dashboards

1. Open Grafana: `http://localhost:3000`
2. Login with `admin/admin`
3. Go to Configuration → Data Sources
4. Verify Prometheus is configured
5. Go to Dashboards → Browse
6. Create a new dashboard or import a Kubernetes dashboard

### Test 5: Test Auto-Scaling (HPA)

```powershell
# Check current HPA status
kubectl get hpa -n apps

# Generate load to trigger scaling (requires a load testing tool or script)
# The HPA will scale pods based on CPU/Memory usage
```

## Viewing Logs

### Application Logs

```powershell
# View logs from all API Rate Limiter pods
kubectl logs -n apps -l app=api-rate-limiter

# Follow logs in real-time
kubectl logs -n apps -l app=api-rate-limiter -f

# View logs from a specific pod
kubectl logs -n apps <pod-name>
```

### Monitoring Logs

```powershell
# Prometheus logs
kubectl logs -n monitoring -l app=prometheus,component=server

# Grafana logs
kubectl logs -n monitoring -l app=grafana
```

## Common Issues and Solutions

### Issue: Docker Desktop Not Running

**Solution:**
```powershell
# Start Docker Desktop from Start menu, or:
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
# Wait for Docker to start, then try again
```

### Issue: Kind Cluster Creation Fails

**Solution:**
```powershell
# Delete existing cluster
kind delete cluster --name k8s-cluster

# Check Docker is running
docker ps

# Try again
.\scripts\create-kind-cluster.ps1
```

### Issue: Pods Stuck in Pending

**Solution:**
```powershell
# Check pod status
kubectl describe pod <pod-name> -n <namespace>

# Check node resources
kubectl describe nodes

# Check events
kubectl get events --all-namespaces --sort-by='.lastTimestamp'
```

### Issue: Cannot Access Services

**Solution:**
```powershell
# Verify port-forward is running
# Check if port is already in use
netstat -ano | findstr :8080

# Use a different port
kubectl port-forward -n apps service/api-rate-limiter 8081:80
```

### Issue: Ansible Playbook Fails

**Solution:**
```powershell
# Check if cluster is accessible
kubectl cluster-info

# Verify kubeconfig
kubectl config view
kubectl config current-context

# Run with verbose output
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml -v
```

## Quick Test Commands Summary

```powershell
# Check everything is running
kubectl get all --all-namespaces

# Quick health check
kubectl get pods -A | findstr Running

# Test application (with port-forward running)
curl http://localhost:8080/health

# Check HPA
kubectl get hpa -A

# View application logs
kubectl logs -n apps -l app=api-rate-limiter --tail=50
```

## Stopping and Cleaning Up

### Stop Port Forwards

Press `Ctrl+C` in the terminal windows running port-forward.

### Stop the Cluster (Keeps it for later)

```powershell
# Cluster stays running, just stop port-forwards
```

### Delete Everything and Start Fresh

```powershell
# Delete all Kubernetes resources
kubectl delete -f kubernetes/ --ignore-not-found=true

# Delete the cluster
kind delete cluster --name k8s-cluster

# Clean Terraform state (optional)
cd terraform
terraform destroy
cd ..
```

## Next Steps

Once everything is running:

1. ✅ Test the API Rate Limiter endpoints
2. ✅ Explore Prometheus metrics
3. ✅ Create Grafana dashboards
4. ✅ Test auto-scaling with load
5. ✅ Review security policies
6. ✅ Customize the application

## Need Help?

If you encounter issues:

1. Check the [SETUP.md](docs/SETUP.md) for detailed troubleshooting
2. Verify all prerequisites are installed
3. Check Docker Desktop is running
4. Review pod logs for errors
5. Ensure sufficient system resources (CPU/Memory)

Happy Testing! 🚀
