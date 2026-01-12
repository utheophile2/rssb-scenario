#!/bin/bash
# Verification script for cluster setup

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "Cluster Setup Verification"
echo "========================================="

# Check cluster connectivity
echo -e "${YELLOW}Checking cluster connectivity...${NC}"
if kubectl cluster-info &> /dev/null; then
    echo -e "${GREEN}✓ Cluster is accessible${NC}"
else
    echo -e "${RED}✗ Cannot access cluster${NC}"
    exit 1
fi

# Check nodes
echo -e "${YELLOW}Checking nodes...${NC}"
NODE_COUNT=$(kubectl get nodes --no-headers | wc -l)
if [ $NODE_COUNT -ge 2 ]; then
    echo -e "${GREEN}✓ Found $NODE_COUNT nodes${NC}"
    kubectl get nodes
else
    echo -e "${RED}✗ Expected at least 2 nodes, found $NODE_COUNT${NC}"
fi

# Check namespaces
echo -e "${YELLOW}Checking namespaces...${NC}"
REQUIRED_NS=("apps" "monitoring" "security")
for ns in "${REQUIRED_NS[@]}"; do
    if kubectl get namespace "$ns" &> /dev/null; then
        echo -e "${GREEN}✓ Namespace '$ns' exists${NC}"
    else
        echo -e "${RED}✗ Namespace '$ns' not found${NC}"
    fi
done

# Check applications
echo -e "${YELLOW}Checking applications...${NC}"
if kubectl get deployment api-rate-limiter -n apps &> /dev/null; then
    READY=$(kubectl get deployment api-rate-limiter -n apps -o jsonpath='{.status.readyReplicas}')
    DESIRED=$(kubectl get deployment api-rate-limiter -n apps -o jsonpath='{.spec.replicas}')
    if [ "$READY" == "$DESIRED" ]; then
        echo -e "${GREEN}✓ API Rate Limiter: $READY/$DESIRED pods ready${NC}"
    else
        echo -e "${YELLOW}⚠ API Rate Limiter: $READY/$DESIRED pods ready${NC}"
    fi
else
    echo -e "${RED}✗ API Rate Limiter deployment not found${NC}"
fi

# Check monitoring
echo -e "${YELLOW}Checking monitoring stack...${NC}"
if kubectl get deployment prometheus-server -n monitoring &> /dev/null; then
    echo -e "${GREEN}✓ Prometheus deployment exists${NC}"
else
    echo -e "${RED}✗ Prometheus deployment not found${NC}"
fi

if kubectl get deployment grafana -n monitoring &> /dev/null; then
    echo -e "${GREEN}✓ Grafana deployment exists${NC}"
else
    echo -e "${RED}✗ Grafana deployment not found${NC}"
fi

if kubectl get daemonset node-exporter -n monitoring &> /dev/null; then
    READY=$(kubectl get daemonset node-exporter -n monitoring -o jsonpath='{.status.numberReady}')
    DESIRED=$(kubectl get daemonset node-exporter -n monitoring -o jsonpath='{.status.desiredNumberScheduled}')
    if [ "$READY" == "$DESIRED" ]; then
        echo -e "${GREEN}✓ Node Exporter: $READY/$DESIRED pods ready${NC}"
    else
        echo -e "${YELLOW}⚠ Node Exporter: $READY/$DESIRED pods ready${NC}"
    fi
else
    echo -e "${RED}✗ Node Exporter daemonset not found${NC}"
fi

# Check services
echo -e "${YELLOW}Checking services...${NC}"
SERVICES=("apps/api-rate-limiter" "monitoring/prometheus-server" "monitoring/grafana")
for svc in "${SERVICES[@]}"; do
    if kubectl get service -n ${svc%/*} ${svc##*/} &> /dev/null; then
        echo -e "${GREEN}✓ Service ${svc##*/} exists${NC}"
    else
        echo -e "${RED}✗ Service ${svc##*/} not found${NC}"
    fi
done

# Check HPA
echo -e "${YELLOW}Checking HPA...${NC}"
if kubectl get hpa api-rate-limiter-hpa -n apps &> /dev/null; then
    echo -e "${GREEN}✓ HPA configured${NC}"
    kubectl get hpa api-rate-limiter-hpa -n apps
else
    echo -e "${RED}✗ HPA not found${NC}"
fi

# Check network policies
echo -e "${YELLOW}Checking network policies...${NC}"
NP_COUNT=$(kubectl get networkpolicies --all-namespaces --no-headers | wc -l)
if [ $NP_COUNT -gt 0 ]; then
    echo -e "${GREEN}✓ Found $NP_COUNT network policies${NC}"
else
    echo -e "${YELLOW}⚠ No network policies found${NC}"
fi

echo ""
echo "========================================="
echo -e "${GREEN}Verification complete!${NC}"
echo "========================================="
