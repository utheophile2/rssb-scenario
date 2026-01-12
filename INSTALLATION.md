# Installation Guide - Required Tools

This guide provides step-by-step instructions for installing all required tools on Windows.

## Prerequisites

- Administrator access
- Internet connection
- Windows 10/11

## Installation Methods

### Method 1: Using Chocolatey (Recommended)

**Step 1: Install Chocolatey (if not already installed)**

Open PowerShell as Administrator and run:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

**Step 2: Install Tools Individually**

```powershell
# Install Terraform (if not already installed)
choco install terraform -y

# Install kubectl (correct package name)
choco install kubernetes-cli -y

# Install Kind
choco install kind -y

# Install Docker Desktop
choco install docker-desktop -y

# Install Python 3
choco install python3 -y
```

**Step 3: Install Ansible and Python packages**

```powershell
# Install Ansible and required packages
pip install ansible ansible-lint kubernetes PyYAML
```

### Method 2: Manual Installation

#### Install Terraform

1. Download from: https://www.terraform.io/downloads
2. Extract to a folder (e.g., `C:\terraform`)
3. Add to PATH environment variable

Or use Chocolatey:
```powershell
choco install terraform -y
```

#### Install kubectl

**Option A: Using Chocolatey (Recommended)**
```powershell
choco install kubernetes-cli -y
```

**Option B: Manual Download**
1. Download kubectl: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/
2. Add kubectl.exe to your PATH

**Option C: Using winget**
```powershell
winget install -e --id Kubernetes.kubectl
```

#### Install Kind

**Option A: Using Chocolatey**
```powershell
choco install kind -y
```

**Option B: Using winget**
```powershell
winget install -e --id Kubernetes.kind
```

**Option C: Manual Download**
1. Download from: https://kind.sigs.k8s.io/docs/user/quick-start/#installation
2. Download `kind-windows-amd64.exe`
3. Rename to `kind.exe` and add to PATH

#### Install Docker Desktop

1. Download from: https://www.docker.com/products/docker-desktop/
2. Run installer
3. Start Docker Desktop after installation

Or use Chocolatey:
```powershell
choco install docker-desktop -y
```

#### Install Python 3

**Option A: Using Chocolatey**
```powershell
choco install python3 -y
```

**Option B: Official Installer**
1. Download from: https://www.python.org/downloads/
2. Run installer
3. **Important:** Check "Add Python to PATH" during installation

#### Install Ansible

After Python is installed:
```powershell
pip install ansible ansible-lint kubernetes PyYAML
```

## Verify Installation

Run these commands to verify all tools are installed:

```powershell
# Check Terraform
terraform version

# Check kubectl
kubectl version --client

# Check Kind
kind version

# Check Docker
docker --version

# Check Python
python --version

# Check Ansible
ansible --version
```

Expected output examples:
```
Terraform v1.14.3
Client Version: version.Info{Major:"1", Minor:"28"...}
kind v0.20.0
Docker version 24.0.0
Python 3.11.0
ansible [core 2.15.0]
```

## Troubleshooting

### kubectl not found in Chocolatey

If you get "kubectl not installed. The package was not found", use:
```powershell
choco install kubernetes-cli -y
```

The package name is `kubernetes-cli`, not `kubectl`.

### Docker Desktop not starting

1. Make sure virtualization is enabled in BIOS
2. Enable WSL 2 (Windows Subsystem for Linux 2)
3. Restart your computer after Docker Desktop installation

### Python/pip not recognized

1. Make sure Python was added to PATH during installation
2. Restart your terminal/PowerShell
3. Try using `py` instead of `python`:
   ```powershell
   py -m pip install ansible ansible-lint kubernetes PyYAML
   ```

### Ansible not found after installation

1. Make sure Python Scripts folder is in PATH
2. Typically: `C:\Users\<YourUsername>\AppData\Local\Programs\Python\Python311\Scripts`
3. Add to PATH if missing, then restart terminal

## Complete Installation Script (PowerShell Admin)

```powershell
# Run as Administrator
Write-Host "Installing required tools..." -ForegroundColor Yellow

# Install Chocolatey packages
Write-Host "Installing Terraform..." -ForegroundColor Cyan
choco install terraform -y

Write-Host "Installing kubectl..." -ForegroundColor Cyan
choco install kubernetes-cli -y

Write-Host "Installing Kind..." -ForegroundColor Cyan
choco install kind -y

Write-Host "Installing Docker Desktop..." -ForegroundColor Cyan
choco install docker-desktop -y

Write-Host "Installing Python 3..." -ForegroundColor Cyan
choco install python3 -y

# Refresh environment variables
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Install Python packages
Write-Host "Installing Ansible and Python packages..." -ForegroundColor Cyan
python -m pip install --upgrade pip
python -m pip install ansible ansible-lint kubernetes PyYAML

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host "Please restart your terminal/PowerShell to use the new tools." -ForegroundColor Yellow

# Verify installations
Write-Host ""
Write-Host "Verifying installations..." -ForegroundColor Yellow
terraform version
kubectl version --client
kind version
docker --version
python --version
ansible --version
```

## Next Steps

After installing all tools:

1. **Start Docker Desktop** - Make sure it's running before creating the cluster
2. **Restart your terminal** - To refresh environment variables
3. **Run the setup script**: `.\scripts\quick-start-local.ps1`

## Quick Reference

| Tool | Chocolatey Package | Alternative Installation |
|------|-------------------|-------------------------|
| Terraform | `terraform` | https://www.terraform.io/downloads |
| kubectl | `kubernetes-cli` | https://kubernetes.io/docs/tasks/tools/ |
| Kind | `kind` | https://kind.sigs.k8s.io/docs/user/quick-start/ |
| Docker Desktop | `docker-desktop` | https://www.docker.com/products/docker-desktop/ |
| Python 3 | `python3` | https://www.python.org/downloads/ |
| Ansible | `pip install ansible` | https://docs.ansible.com/ansible/latest/installation_guide/ |
