#!/bin/bash
set -e

CLUSTER_NAME="${cluster_name}"
NODE_COUNT=${node_count}
K8S_VERSION="${kubernetes_version}"

echo "Creating Kind cluster: $CLUSTER_NAME"

# Create Kind cluster configuration
cat <<EOF | kind create cluster --name $CLUSTER_NAME --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: $CLUSTER_NAME
nodes:
- role: control-plane
  kubeadmConfigPatches:
  - |
    kind: InitConfiguration
    nodeRegistration:
      kubeletExtraArgs:
        node-labels: "ingress-ready=true"
  extraPortMappings:
  - containerPort: 80
    hostPort: 80
    protocol: TCP
  - containerPort: 443
    hostPort: 443
    protocol: TCP
  - containerPort: 30000
    hostPort: 30000
    protocol: TCP
$(for i in $(seq 1 $NODE_COUNT); do
echo "- role: worker"
done)
EOF

echo "Kind cluster created successfully!"
echo "To use this cluster: kubectl config use-context kind-$CLUSTER_NAME"
