# PowerShell script to create Kind cluster
param()

$CLUSTER_NAME = "${cluster_name}"
$NODE_COUNT = ${node_count}
$K8S_VERSION = "${kubernetes_version}"

Write-Host "Creating Kind cluster: $CLUSTER_NAME" -ForegroundColor Green

# Create Kind cluster configuration
$kindConfig = @"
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
"@

# Add worker nodes
for ($i = 1; $i -le $NODE_COUNT; $i++) {
    $kindConfig += "`n- role: worker`n"
}

# Save config temporarily
$tempConfig = [System.IO.Path]::GetTempFileName() + ".yaml"
$kindConfig | Out-File -FilePath $tempConfig -Encoding utf8

try {
    # Create cluster
    kind create cluster --name $CLUSTER_NAME --config=$tempConfig
    
    Write-Host "Kind cluster created successfully!" -ForegroundColor Green
    Write-Host "To use this cluster: kubectl config use-context kind-$CLUSTER_NAME" -ForegroundColor Yellow
} finally {
    # Cleanup temp file
    if (Test-Path $tempConfig) {
        Remove-Item $tempConfig -Force
    }
}
