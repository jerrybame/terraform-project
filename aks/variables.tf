variable "subscription_id" {
  description = "Azure subscription ID. If null, the ARM_SUBSCRIPTION_ID environment variable is used."
  type        = string
  default     = null
  nullable    = true
}

variable "resource_group_name" {
  description = "Name of the resource group that will contain the AKS cluster"
  type        = string
  default     = "aks-group-sand-rg"
}

variable "location" {
  description = "Azure region to deploy into"
  type        = string
  default     = "eastus"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-group-sand"
}

variable "dns_prefix" {
  description = "DNS prefix used for the cluster's API server"
  type        = string
  default     = "aks-group-sand"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the AKS cluster. If null, AKS uses its default."
  type        = string
  default     = null
  nullable    = true
}

variable "default_node_pool_name" {
  description = "Name of the default (system) node pool. Max 12 lowercase alphanumeric characters."
  type        = string
  default     = "system"
}

variable "node_vm_size" {
  description = "VM size for the node pool"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "node_count" {
  description = "Number of nodes in the default node pool (initial count when autoscaling is enabled)"
  type        = number
  default     = 2
}

variable "enable_auto_scaling" {
  description = "Enable cluster autoscaler on the default node pool"
  type        = bool
  default     = true
}

variable "min_node_count" {
  description = "Minimum node count when autoscaling is enabled"
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum node count when autoscaling is enabled"
  type        = number
  default     = 3
}

variable "os_disk_size_gb" {
  description = "OS disk size (GB) for each node"
  type        = number
  default     = 50
}

variable "network_plugin" {
  description = "Network plugin for the cluster (azure or kubenet)"
  type        = string
  default     = "azure"
}

variable "environment" {
  description = "Environment tag (e.g. dev, staging, prod)"
  type        = string
  default     = "sandbox"
}
