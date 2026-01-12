#!/bin/bash
set -e

CLUSTER_NAME="${cluster_name}"
NODE_COUNT=${node_count}

echo "Creating K3s cluster: $CLUSTER_NAME"
echo "Note: K3s installation requires root/sudo privileges"

# Install K3s
if [ ! -f /usr/local/bin/k3s ]; then
    echo "Installing K3s..."
    curl -sfL https://get.k3s.io | sh -
fi

# Start K3s service
sudo systemctl enable k3s
sudo systemctl start k3s

# Wait for cluster to be ready
echo "Waiting for cluster to be ready..."
sudo kubectl wait --for=condition=Ready nodes --all --timeout=300s

echo "K3s cluster created successfully!"
echo "Kubeconfig location: /etc/rancher/k3s/k3s.yaml"
