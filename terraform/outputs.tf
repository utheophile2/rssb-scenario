output "cluster_name" {
  description = "Name of the Kubernetes cluster"
  value       = var.cluster_name
}

output "cluster_type" {
  description = "Type of cluster deployment"
  value       = var.cluster_type
}

output "node_count" {
  description = "Number of worker nodes"
  value       = var.node_count
}

output "kubernetes_version" {
  description = "Kubernetes version"
  value       = var.kubernetes_version
}

output "config_file" {
  description = "Path to cluster configuration file"
  value       = "${path.module}/../ansible/inventory/cluster_config.yaml"
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file"
  value = var.cluster_type == "kind" ? "~/.kube/config" : var.cluster_type == "minikube" ? "~/.kube/config" : "/etc/rancher/k3s/k3s.yaml"
}
