# Quick Start Guide

Get your Kubernetes cluster up and running in 5 minutes!

## Prerequisites Check

Before starting, ensure you have:
- Docker Desktop running
- kubectl installed
- Terraform installed
- Ansible installed
- Kind installed (for local cluster)

## One-Command Setup (Windows PowerShell)

```powershell
.\scripts\setup-cluster.ps1
```

## One-Command Setup (Linux/macOS)

```bash
chmod +x scripts/setup-cluster.sh
./scripts/setup-cluster.sh
```

## Manual Setup (Step by Step)

### 1. Initialize Terraform

```bash
cd terraform
terraform init
terraform apply
cd ..
```

### 2. Create Cluster

**Windows:**
```powershell
.\scripts\create-kind-cluster.ps1
```

**Linux/macOS:**
```bash
chmod +x scripts/create-kind-cluster.sh
./scripts/create-kind-cluster.sh
```

### 3. Setup with Ansible

```bash
cd ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
cd ..
```

### 4. Deploy Everything

```bash
kubectl apply -f kubernetes/namespace/
kubectl apply -f kubernetes/monitoring/
kubectl apply -f kubernetes/apps/
kubectl apply -f kubernetes/security/
```

### 5. Verify

```bash
# Check cluster
kubectl get nodes

# Check pods
kubectl get pods --all-namespaces

# Run verification script
.\scripts\verify-setup.ps1  # Windows
./scripts/verify-setup.sh   # Linux/Mac
```

## Access Services

### Grafana Dashboard

```bash
kubectl port-forward -n monitoring service/grafana 3000:3000
# Open: http://localhost:3000
# Credentials: admin/admin
```

### Prometheus

```bash
kubectl port-forward -n monitoring service/prometheus-server 9090:9090
# Open: http://localhost:9090
```

### API Rate Limiter

```bash
kubectl port-forward -n apps service/api-rate-limiter 8080:80
# Open: http://localhost:8080
```

## Common Commands

```bash
# View all resources
kubectl get all --all-namespaces

# Check application logs
kubectl logs -n apps -l app=api-rate-limiter

# Scale application
kubectl scale deployment api-rate-limiter -n apps --replicas=5

# Describe resource
kubectl describe pod <pod-name> -n <namespace>

# Get events
kubectl get events --all-namespaces --sort-by='.lastTimestamp'
```

## Troubleshooting

**Cluster not accessible:**
```bash
kubectl cluster-info
kubectl config current-context
```

**Pods not starting:**
```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace>
```

**Clean and restart:**
```bash
kind delete cluster --name k8s-cluster
# Then run setup again
```

## Next Steps

1. Read [SETUP.md](docs/SETUP.md) for detailed setup instructions
2. Review [ARCHITECTURE.md](docs/ARCHITECTURE.md) to understand the system
3. Customize the application or add your own
4. Set up CI/CD with GitHub Actions

## Need Help?

- Check the [SETUP.md](docs/SETUP.md) for detailed instructions
- Review [ARCHITECTURE.md](docs/ARCHITECTURE.md) for system overview
- Open an issue on GitHub
