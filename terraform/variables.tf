variable "cluster_name" {
  description = "Name of the Kubernetes cluster"
  type        = string
  default     = "k8s-cluster"
}

variable "cluster_type" {
  description = "Type of cluster deployment: kind (local), minikube (local), or k3s (lightweight)"
  type        = string
  default     = "kind"
  
  validation {
    condition     = contains(["kind", "minikube", "k3s"], var.cluster_type)
    error_message = "Cluster type must be one of: kind, minikube, k3s."
  }
}

variable "node_count" {
  description = "Number of worker nodes in the cluster"
  type        = number
  default     = 2
  
  validation {
    condition     = var.node_count >= 1 && var.node_count <= 10
    error_message = "Node count must be between 1 and 10."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes version to install"
  type        = string
  default     = "1.28.0"
}

variable "enable_monitoring" {
  description = "Enable monitoring stack deployment"
  type        = bool
  default     = true
}

variable "enable_security_policies" {
  description = "Enable security policies (PSP, Network Policies)"
  type        = bool
  default     = true
}
