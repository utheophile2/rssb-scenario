# Architecture Documentation

## System Architecture

### High-Level Overview

```
┌──────────────────────────────────────────────────────────────┐
│                     GitHub Repository                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐   │
│  │ Terraform    │  │ Ansible      │  │ K8s Manifests    │   │
│  │ (IaC)        │  │ (Config Mgmt)│  │ (App Definitions)│   │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────────┘   │
│         │                  │                  │                │
│         └──────────────────┼──────────────────┘                │
│                            │                                   │
│                    ┌───────▼────────┐                          │
│                    │ GitHub Actions │                          │
│                    │   CI/CD Pipeline                           │
│                    └───────┬────────┘                          │
└────────────────────────────┼───────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────┐
│              Kubernetes Cluster (Local/Virtualized)            │
│                                                               │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │              Control Plane Node                         │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐             │ │
│  │  │ API      │  │ etcd     │  │ Scheduler│             │ │
│  │  │ Server   │  │          │  │          │             │ │
│  │  └──────────┘  └──────────┘  └──────────┘             │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                               │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │              Worker Nodes (2+)                          │ │
│  │                                                         │ │
│  │  ┌───────────────────────────────────────────────────┐ │ │
│  │  │        Apps Namespace                             │ │ │
│  │  │  ┌─────────────────────────────────────────────┐ │ │ │
│  │  │  │  API Rate Limiter (Deployment)             │ │ │ │
│  │  │  │  - Replicas: 3                             │ │ │ │
│  │  │  │  - HPA: 2-10 pods                          │ │ │ │
│  │  │  │  - Service: ClusterIP                      │ │ │ │
│  │  │  │  - NetworkPolicy: Restricted               │ │ │ │
│  │  │  └─────────────────────────────────────────────┘ │ │ │
│  │  └───────────────────────────────────────────────────┘ │ │
│  │                                                         │ │
│  │  ┌───────────────────────────────────────────────────┐ │ │
│  │  │        Monitoring Namespace                       │ │ │
│  │  │  ┌──────────────┐  ┌──────────────┐             │ │ │
│  │  │  │ Prometheus   │  │ Grafana      │             │ │ │
│  │  │  │ - Scraping   │  │ - Dashboards │             │ │ │
│  │  │  │ - Storage    │  │ - Alerts     │             │ │ │
│  │  │  └──────────────┘  └──────────────┘             │ │ │
│  │  │  ┌──────────────┐                               │ │ │
│  │  │  │ Node Exporter│                               │ │ │
│  │  │  │ (DaemonSet)  │                               │ │ │
│  │  │  └──────────────┘                               │ │ │
│  │  └───────────────────────────────────────────────────┘ │ │
│  │                                                         │ │
│  │  ┌───────────────────────────────────────────────────┐ │ │
│  │  │        Security Policies                          │ │ │
│  │  │  - NetworkPolicies                                │ │ │
│  │  │  - ResourceQuotas                                 │ │ │
│  │  │  - LimitRanges                                    │ │ │
│  │  │  - Pod Security Standards                         │ │ │
│  │  └───────────────────────────────────────────────────┘ │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. Infrastructure Layer (Terraform)

**Purpose**: Define and provision infrastructure

**Key Files**:
- `terraform/main.tf`: Main configuration
- `terraform/variables.tf`: Input variables
- `terraform/outputs.tf`: Output values
- `terraform/templates/`: Cluster creation scripts

**Supported Platforms**:
- **Kind**: Local development (Docker-based)
- **Minikube**: Local development with VM
- **K3s**: Lightweight production-ready cluster

### 2. Configuration Layer (Ansible)

**Purpose**: Configure and harden the cluster

**Key Playbooks**:
- `setup-cluster.yml`: Initial cluster setup
- `security-hardening.yml`: Security policies and hardening

**Features**:
- Namespace creation
- Node labeling
- Resource quotas
- Network policies
- Pod security policies

### 3. Application Layer (Kubernetes Manifests)

#### API Rate Limiter Application

**Components**:
- **Deployment**: 3 replicas with auto-scaling (HPA)
- **Service**: ClusterIP service for internal access
- **ConfigMap**: Nginx configuration for rate limiting
- **HPA**: Scales 2-10 pods based on CPU/Memory
- **NetworkPolicy**: Restricts ingress/egress traffic

**Features**:
- Rate limiting: 100 requests/minute
- Burst capacity: 20 requests
- Health checks: /health, /ready endpoints
- Resource limits: CPU 500m, Memory 512Mi per pod

### 4. Monitoring Layer

#### Prometheus

**Configuration**:
- Scrapes metrics every 15 seconds
- Retention: 15 days
- Targets:
  - Kubernetes API server
  - Kubernetes nodes
  - Kubernetes pods
  - cAdvisor (container metrics)
  - API Rate Limiter application
  - Node Exporter

**Storage**: EmptyDir (in-memory, consider PV for production)

#### Grafana

**Configuration**:
- Datasource: Prometheus
- Dashboards: Custom and community dashboards
- Access: NodePort 30000

**Credentials**: admin/admin (change in production!)

#### Node Exporter

**Configuration**:
- DaemonSet: One pod per node
- Metrics: Node-level metrics (CPU, memory, disk, network)

### 5. Security Layer

#### Network Policies

**Default Deny**: All namespaces start with deny-all policies

**Allowed Traffic**:
- Apps namespace: HTTP traffic from ingress controller
- Monitoring namespace: Prometheus scraping from all pods

#### Resource Management

**ResourceQuotas**:
- Apps namespace: 4 CPU, 8Gi memory requests
- Limits: 8 CPU, 16Gi memory

**LimitRanges**:
- Default requests: 250m CPU, 256Mi memory
- Default limits: 500m CPU, 512Mi memory

### 6. CI/CD Pipeline (GitHub Actions)

**Workflows**:

1. **Terraform Validate**
   - Format check
   - Syntax validation
   - Planning

2. **Ansible Lint**
   - Playbook syntax check
   - Best practices validation

3. **Kubernetes Manifests Validate**
   - Dry-run validation
   - Schema validation

4. **Docker Build**
   - Build application images
   - Push to registry (optional)

5. **Deploy to Cluster**
   - Apply Kubernetes manifests
   - Verify deployments

6. **Security Scan**
   - Trivy vulnerability scanning
   - SARIF report upload

## Data Flow

### Application Request Flow

```
Client Request
    ↓
Ingress Controller (if configured)
    ↓
API Rate Limiter Service
    ↓
API Rate Limiter Pods (load balanced)
    ↓
Backend Service (if configured)
```

### Monitoring Data Flow

```
Kubernetes Components
    ↓
Metrics Exposed (Port 9100, 9090, etc.)
    ↓
Prometheus Scraping (every 15s)
    ↓
Prometheus Storage
    ↓
Grafana Queries
    ↓
Dashboards Visualization
```

## Scalability

### Horizontal Scaling

- **HPA**: Automatically scales pods based on CPU/Memory
- **Cluster**: Add more worker nodes as needed
- **Replicas**: Adjust deployment replicas

### Vertical Scaling

- **Resource Requests/Limits**: Increase in manifests
- **ResourceQuotas**: Adjust namespace quotas
- **Node Resources**: Add more CPU/Memory to nodes

## Security Considerations

### Current Implementation

✅ Network isolation with NetworkPolicies
✅ Resource quotas and limits
✅ Non-root containers
✅ RBAC for Prometheus
✅ Secrets management
✅ Security scanning in CI/CD

### Production Recommendations

- [ ] Use external secrets management (Vault, Sealed Secrets)
- [ ] Enable Pod Security Standards (PSP/PSA)
- [ ] Implement OPA/Gatekeeper policies
- [ ] Use TLS for all communications
- [ ] Enable audit logging
- [ ] Regular security updates
- [ ] Multi-factor authentication for Grafana
- [ ] Encrypt secrets at rest
- [ ] Network segmentation
- [ ] Image scanning in CI/CD

## Disaster Recovery

### Backup Strategy

1. **Kubernetes Resources**: Export manifests (already in Git)
2. **Prometheus Data**: Backup storage volume
3. **Grafana Dashboards**: Export JSON configurations
4. **Configuration**: Terraform state (consider remote backend)

### Recovery Procedure

1. Restore Terraform state
2. Recreate cluster using Terraform
3. Apply Ansible playbooks
4. Deploy Kubernetes manifests
5. Restore Prometheus data (if applicable)

## Performance Tuning

### Cluster Performance

- **Node Size**: Minimum 2 CPU, 4GB RAM per node
- **Docker**: Increase max containers per node
- **kubelet**: Adjust eviction thresholds

### Application Performance

- **Resource Requests**: Set based on actual usage
- **Replica Count**: Adjust based on load
- **HPA Metrics**: Fine-tune thresholds

### Monitoring Performance

- **Prometheus Retention**: Adjust based on storage
- **Scrape Interval**: Balance freshness vs. load
- **Alert Rules**: Optimize evaluation intervals
