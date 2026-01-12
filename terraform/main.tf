terraform {
  required_version = ">= 1.0"
  
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.1"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.1"
    }
  }
  
  # Uncomment and configure for remote state backend (optional)
  # backend "s3" {
  #   bucket = "terraform-state-bucket"
  #   key    = "kubernetes-cluster/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

# Local values
locals {
  timestamp = timestamp()
  date      = formatdate("YYYY-MM-DD", local.timestamp)
}

# Output cluster configuration for Ansible
resource "local_file" "cluster_config" {
  filename = "${path.module}/../ansible/inventory/cluster_config.yaml"
  content = yamlencode({
    cluster_name       = var.cluster_name
    cluster_type       = var.cluster_type
    node_count         = var.node_count
    kubernetes_version = var.kubernetes_version
    created_at         = local.timestamp
  })
}

# Generate scripts for cluster creation
resource "local_file" "kind_cluster_script" {
  count    = var.cluster_type == "kind" ? 1 : 0
  filename = "${path.module}/../scripts/create-kind-cluster.sh"
  content = templatefile("${path.module}/templates/kind-cluster.sh.tpl", {
    cluster_name       = var.cluster_name
    node_count         = var.node_count
    kubernetes_version = var.kubernetes_version
  })
}

resource "local_file" "kind_cluster_script_windows" {
  count    = var.cluster_type == "kind" ? 1 : 0
  filename = "${path.module}/../scripts/create-kind-cluster.ps1"
  content = templatefile("${path.module}/templates/kind-cluster.ps1.tpl", {
    cluster_name       = var.cluster_name
    node_count         = var.node_count
    kubernetes_version = var.kubernetes_version
  })
}

resource "local_file" "k3s_cluster_script" {
  count    = var.cluster_type == "k3s" ? 1 : 0
  filename = "${path.module}/../scripts/create-k3s-cluster.sh"
  content = templatefile("${path.module}/templates/k3s-cluster.sh.tpl", {
    cluster_name = var.cluster_name
    node_count   = var.node_count
  })
}

# Outputs
output "cluster_name" {
  description = "Name of the Kubernetes cluster"
  value       = var.cluster_name
}

output "cluster_type" {
  description = "Type of the cluster"
  value       = var.cluster_type
}

output "next_steps" {
  description = "Next steps to complete the setup"
  value = <<-EOT
    Cluster configuration generated!
    
    Next steps:
    1. Run the cluster creation script: scripts/create-${var.cluster_type}-cluster.ps1 (or .sh on Linux/Mac)
    2. Run Ansible playbooks: cd ansible && ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml
    3. Deploy Kubernetes manifests: kubectl apply -f kubernetes/
    
    EOT
}
