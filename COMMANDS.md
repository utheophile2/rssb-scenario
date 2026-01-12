# Quick Command Reference

## 🎯 Fastest Way to Run Locally

### One-Command Setup (Recommended)
```powershell
.\scripts\quick-start-local.ps1
```

Then access services in separate terminals (see below).

---

## 📋 Manual Step-by-Step Commands

### 1. Setup Infrastructure
```powershell
cd terraform
terraform init
terraform apply -auto-approve
cd ..
```

### 2. Create Cluster
```powershell
.\scripts\create-kind-cluster.ps1
```

### 3. Verify Cluster
```powershell
kubectl get nodes
```

### 4. Setup with Ansible
```powershell
cd ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
cd ..
```

### 5. Deploy Everything
```powershell
kubectl apply -f kubernetes/namespace/
kubectl apply -f kubernetes/monitoring/
kubectl apply -f kubernetes/apps/
kubectl apply -f kubernetes/security/
```

### 6. Wait for Pods (30-60 seconds)
```powershell
kubectl get pods --all-namespaces -w
# Press Ctrl+C when all pods are Running
```

---

## 🌐 Access Services

### Terminal 1: API Rate Limiter
```powershell
kubectl port-forward -n apps service/api-rate-limiter 8080:80
```
**Access:** http://localhost:8080

### Terminal 2: Grafana
```powershell
kubectl port-forward -n monitoring service/grafana 3000:3000
```
**Access:** http://localhost:3000  
**Login:** admin / admin

### Terminal 3: Prometheus
```powershell
kubectl port-forward -n monitoring service/prometheus-server 9090:9090
```
**Access:** http://localhost:9090

---

## ✅ Verification Commands

```powershell
# Check everything is running
kubectl get pods --all-namespaces

# Check services
kubectl get services --all-namespaces

# Check deployments
kubectl get deployments --all-namespaces

# View application logs
kubectl logs -n apps -l app=api-rate-limiter

# Run verification script
.\scripts\verify-setup.ps1
```

---

## 🧪 Test the Application

### Basic Test (with port-forward running)
```powershell
# Test health endpoint
curl http://localhost:8080/health

# Test main endpoint
curl http://localhost:8080

# Test API endpoint
curl http://localhost:8080/api
```

### Rate Limiting Test
```powershell
# Send 150 requests (limit is 100/min)
1..150 | ForEach-Object { curl http://localhost:8080/api }
```

### Inside Cluster Test
```powershell
kubectl run -it --rm test-pod --image=curlimages/curl --restart=Never -- sh
# Inside pod:
curl http://api-rate-limiter.apps.svc.cluster.local/
exit
```

---

## 📊 Monitoring Commands

```powershell
# Check Prometheus targets
kubectl port-forward -n monitoring service/prometheus-server 9090:9090
# Then visit: http://localhost:9090/targets

# View Prometheus logs
kubectl logs -n monitoring -l app=prometheus,component=server

# View Grafana logs
kubectl logs -n monitoring -l app=grafana

# Check Node Exporter
kubectl get pods -n monitoring -l app=node-exporter
```

---

## 🔧 Troubleshooting Commands

```powershell
# Check pod status and events
kubectl describe pod <pod-name> -n <namespace>

# View all events
kubectl get events --all-namespaces --sort-by='.lastTimestamp'

# Check node resources
kubectl describe nodes

# Check HPA status
kubectl get hpa --all-namespaces

# Restart a deployment
kubectl rollout restart deployment/<deployment-name> -n <namespace>

# Scale a deployment
kubectl scale deployment api-rate-limiter -n apps --replicas=5
```

---

## 🧹 Cleanup Commands

### Stop Port Forwards
Press `Ctrl+C` in the terminal windows

### Delete Resources (Keep Cluster)
```powershell
kubectl delete -f kubernetes/ --ignore-not-found=true
```

### Delete Everything (Including Cluster)
```powershell
kubectl delete -f kubernetes/ --ignore-not-found=true
kind delete cluster --name k8s-cluster
```

### Complete Cleanup (Including Terraform)
```powershell
kubectl delete -f kubernetes/ --ignore-not-found=true
kind delete cluster --name k8s-cluster
cd terraform
terraform destroy
cd ..
```

---

## 📝 Common Workflows

### Deploy a Change
```powershell
# Edit your manifest file, then:
kubectl apply -f kubernetes/apps/api-rate-limiter-deployment.yaml

# Or apply everything:
kubectl apply -f kubernetes/apps/
```

### View Real-time Logs
```powershell
# Follow logs from all API Rate Limiter pods
kubectl logs -n apps -l app=api-rate-limiter -f

# Follow logs from specific pod
kubectl logs -n apps <pod-name> -f
```

### Debug a Pod
```powershell
# Describe pod (shows events, status, etc.)
kubectl describe pod <pod-name> -n apps

# Execute into a pod
kubectl exec -it <pod-name> -n apps -- sh

# Get pod YAML
kubectl get pod <pod-name> -n apps -o yaml
```

---

## 🔐 Security Commands

```powershell
# Check Network Policies
kubectl get networkpolicies --all-namespaces

# Check Resource Quotas
kubectl get resourcequota --all-namespaces

# Check Limit Ranges
kubectl get limitrange --all-namespaces

# Check RBAC
kubectl get clusterrolebindings
kubectl get rolebindings --all-namespaces
```

---

## 💡 Tips

1. **Keep port-forward terminals open** - They need to stay running to access services
2. **Use `kubectl get pods -w`** - Watch pods in real-time
3. **Check logs first** - Most issues can be diagnosed from logs
4. **Use `--ignore-not-found=true`** - Avoids errors when deleting resources
5. **Check events** - `kubectl get events` shows what's happening in the cluster
