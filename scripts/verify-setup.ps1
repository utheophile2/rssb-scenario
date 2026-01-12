# PowerShell verification script for cluster setup

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Cluster Setup Verification" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# Check cluster connectivity
Write-Host "Checking cluster connectivity..." -ForegroundColor Yellow
try {
    $null = kubectl cluster-info 2>$null
    Write-Host "✓ Cluster is accessible" -ForegroundColor Green
} catch {
    Write-Host "✗ Cannot access cluster" -ForegroundColor Red
    exit 1
}

# Check nodes
Write-Host "Checking nodes..." -ForegroundColor Yellow
$nodes = kubectl get nodes --no-headers 2>$null
$nodeCount = ($nodes | Measure-Object -Line).Lines
if ($nodeCount -ge 2) {
    Write-Host "✓ Found $nodeCount nodes" -ForegroundColor Green
    kubectl get nodes
} else {
    Write-Host "✗ Expected at least 2 nodes, found $nodeCount" -ForegroundColor Red
}

# Check namespaces
Write-Host "Checking namespaces..." -ForegroundColor Yellow
$requiredNS = @("apps", "monitoring", "security")
foreach ($ns in $requiredNS) {
    try {
        $null = kubectl get namespace $ns 2>$null
        Write-Host "✓ Namespace '$ns' exists" -ForegroundColor Green
    } catch {
        Write-Host "✗ Namespace '$ns' not found" -ForegroundColor Red
    }
}

# Check applications
Write-Host "Checking applications..." -ForegroundColor Yellow
try {
    $deployment = kubectl get deployment api-rate-limiter -n apps -o json 2>$null | ConvertFrom-Json
    $ready = $deployment.status.readyReplicas
    $desired = $deployment.spec.replicas
    if ($ready -eq $desired) {
        Write-Host "✓ API Rate Limiter: $ready/$desired pods ready" -ForegroundColor Green
    } else {
        Write-Host "⚠ API Rate Limiter: $ready/$desired pods ready" -ForegroundColor Yellow
    }
} catch {
    Write-Host "✗ API Rate Limiter deployment not found" -ForegroundColor Red
}

# Check monitoring
Write-Host "Checking monitoring stack..." -ForegroundColor Yellow
try {
    $null = kubectl get deployment prometheus-server -n monitoring 2>$null
    Write-Host "✓ Prometheus deployment exists" -ForegroundColor Green
} catch {
    Write-Host "✗ Prometheus deployment not found" -ForegroundColor Red
}

try {
    $null = kubectl get deployment grafana -n monitoring 2>$null
    Write-Host "✓ Grafana deployment exists" -ForegroundColor Green
} catch {
    Write-Host "✗ Grafana deployment not found" -ForegroundColor Red
}

try {
    $ds = kubectl get daemonset node-exporter -n monitoring -o json 2>$null | ConvertFrom-Json
    $ready = $ds.status.numberReady
    $desired = $ds.status.desiredNumberScheduled
    if ($ready -eq $desired) {
        Write-Host "✓ Node Exporter: $ready/$desired pods ready" -ForegroundColor Green
    } else {
        Write-Host "⚠ Node Exporter: $ready/$desired pods ready" -ForegroundColor Yellow
    }
} catch {
    Write-Host "✗ Node Exporter daemonset not found" -ForegroundColor Red
}

# Check HPA
Write-Host "Checking HPA..." -ForegroundColor Yellow
try {
    $null = kubectl get hpa api-rate-limiter-hpa -n apps 2>$null
    Write-Host "✓ HPA configured" -ForegroundColor Green
    kubectl get hpa api-rate-limiter-hpa -n apps
} catch {
    Write-Host "✗ HPA not found" -ForegroundColor Red
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Verification complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
