# Kubernetes Cluster with CI/CD and Monitoring

A complete Kubernetes infrastructure solution with automated provisioning, CI/CD pipeline, and comprehensive monitoring.

## Project Overview

This project implements:
- **Kubernetes Cluster**: Deployed locally or in virtualized environment
- **Infrastructure as Code**: Terraform for provisioning
- **Configuration Management**: Ansible for cluster setup
- **CI/CD Pipeline**: GitHub Actions for automated deployments
- **Monitoring**: Prometheus + Grafana for infrastructure monitoring
- **Application**: API Rate Limiter service

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                  GitHub Repository                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Terraform    │  │ Ansible      │  │ K8s Manifests│  │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │
│         │                  │                  │          │
│         └──────────────────┼──────────────────┘          │
│                            │                             │
│                    ┌───────▼────────┐                    │
│                    │  GitHub Actions│                    │
│                    │    CI/CD Pipeline                   │
│                    └───────┬────────┘                    │
└────────────────────────────┼─────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────┐
│              Kubernetes Cluster                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ API Rate     │  │ Monitoring   │  │ Security     │  │
│  │ Limiter      │  │ (Prometheus/ │  │ Policies     │  │
│  │ Application  │  │  Grafana)    │  │ (OPA/PSP)    │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## Directory Structure

```
.
├── terraform/              # Infrastructure provisioning
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── modules/
├── ansible/                # Configuration management
│   ├── playbooks/
│   ├── roles/
│   └── inventory/
├── kubernetes/             # K8s manifests
│   ├── apps/
│   ├── monitoring/
│   ├── security/
│   └── namespace/
├── .github/                # CI/CD workflows
│   └── workflows/
├── scripts/                # Utility scripts
└── README.md

```

## Prerequisites

- **Terraform** >= 1.0
- **Ansible** >= 2.9
- **kubectl** >= 1.20
- **Docker** (for local development)
- **Kind** or **Minikube** (for local cluster)
- **Git** for version control

## 🚀 Local Testing

**Want to test locally right now?** See [LOCAL_TESTING.md](LOCAL_TESTING.md) for detailed instructions.

**Quick local test:**
```powershell
# Run the automated setup script
.\scripts\quick-start-local.ps1

# Then in separate terminals, access services:
kubectl port-forward -n apps service/api-rate-limiter 8080:80
kubectl port-forward -n monitoring service/grafana 3000:3000
kubectl port-forward -n monitoring service/prometheus-server 9090:9090
```

## Quick Start

### Option 1: Automated Setup (Recommended)

**Windows PowerShell:**
```powershell
.\scripts\setup-cluster.ps1
```

**Linux/macOS:**
```bash
chmod +x scripts/setup-cluster.sh
./scripts/setup-cluster.sh
```

### Option 2: Manual Setup

**Step 1: Clone and Setup**
```bash
git clone <your-repo-url>
cd "Terrafom pr"
```

**Step 2: Provision Infrastructure**
```bash
cd terraform
terraform init
terraform plan
terraform apply
cd ..
```

**Step 3: Create Kubernetes Cluster**

Windows:
```powershell
.\scripts\create-kind-cluster.ps1
```

Linux/macOS:
```bash
chmod +x scripts/create-kind-cluster.sh
./scripts/create-kind-cluster.sh
```

**Step 4: Configure Cluster with Ansible**
```bash
cd ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
ansible-playbook -i inventory/hosts playbooks/security-hardening.yml
cd ..
```

**Step 5: Deploy All Resources**
```bash
kubectl apply -f kubernetes/namespace/
kubectl apply -f kubernetes/monitoring/
kubectl apply -f kubernetes/apps/
kubectl apply -f kubernetes/security/
```

**Step 6: Verify Setup**
```bash
.\scripts\verify-setup.ps1  # Windows
./scripts/verify-setup.sh   # Linux/Mac
```

📖 **For detailed instructions, see [QUICKSTART.md](QUICKSTART.md) or [docs/SETUP.md](docs/SETUP.md)**

## Detailed Steps

See [SETUP.md](docs/SETUP.md) for detailed step-by-step instructions.

## Features

- ✅ Infrastructure as Code with Terraform
- ✅ Automated configuration with Ansible
- ✅ CI/CD with GitHub Actions
- ✅ Security hardening and policies
- ✅ Comprehensive monitoring
- ✅ Scalable architecture
- ✅ Local and cloud deployment options

## Monitoring

Access Grafana dashboard:
- URL: `http://localhost:3000` (when port-forwarded)
- Default credentials: `admin/admin`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

MIT License
