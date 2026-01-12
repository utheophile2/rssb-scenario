#!/bin/bash
set -e

echo "========================================="
echo "Kubernetes Cluster Setup Script"
echo "========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
check_prerequisites() {
    echo -e "${YELLOW}Checking prerequisites...${NC}"
    
    local missing_tools=()
    
    command -v terraform >/dev/null 2>&1 || missing_tools+=("terraform")
    command -v kubectl >/dev/null 2>&1 || missing_tools+=("kubectl")
    command -v kind >/dev/null 2>&1 || missing_tools+=("kind")
    command -v docker >/dev/null 2>&1 || missing_tools+=("docker")
    command -v ansible >/dev/null 2>&1 || missing_tools+=("ansible")
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        echo -e "${RED}Missing tools: ${missing_tools[*]}${NC}"
        echo "Please install missing tools before proceeding."
        exit 1
    fi
    
    echo -e "${GREEN}All prerequisites met!${NC}"
}

# Main setup
main() {
    check_prerequisites
    
    echo -e "${YELLOW}Step 1: Running Terraform...${NC}"
    cd terraform
    terraform init
    terraform plan
    read -p "Apply Terraform changes? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        terraform apply
    fi
    cd ..
    
    echo -e "${YELLOW}Step 2: Creating Kubernetes cluster...${NC}"
    if [ -f "scripts/create-kind-cluster.sh" ]; then
        chmod +x scripts/create-kind-cluster.sh
        ./scripts/create-kind-cluster.sh
    fi
    
    echo -e "${YELLOW}Step 3: Waiting for cluster to be ready...${NC}"
    sleep 10
    kubectl wait --for=condition=Ready nodes --all --timeout=300s
    
    echo -e "${YELLOW}Step 4: Running Ansible playbooks...${NC}"
    cd ansible
    ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
    ansible-playbook -i inventory/hosts playbooks/security-hardening.yml
    cd ..
    
    echo -e "${YELLOW}Step 5: Deploying monitoring...${NC}"
    kubectl apply -f kubernetes/monitoring/
    
    echo -e "${YELLOW}Step 6: Deploying application...${NC}"
    kubectl apply -f kubernetes/apps/
    
    echo -e "${YELLOW}Step 7: Applying security policies...${NC}"
    kubectl apply -f kubernetes/security/
    
    echo -e "${GREEN}=========================================${NC}"
    echo -e "${GREEN}Setup completed successfully!${NC}"
    echo -e "${GREEN}=========================================${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Check cluster status: kubectl get nodes"
    echo "2. Check pods: kubectl get pods --all-namespaces"
    echo "3. Access Grafana: kubectl port-forward -n monitoring service/grafana 3000:3000"
    echo "4. Access Prometheus: kubectl port-forward -n monitoring service/prometheus-server 9090:9090"
}

main "$@"
