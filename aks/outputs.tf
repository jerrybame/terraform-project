output "cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.name
}

output "resource_group_name" {
  description = "Resource group containing the AKS cluster"
  value       = azurerm_resource_group.main.name
}

output "node_resource_group" {
  description = "Auto-generated resource group that holds the cluster's node resources"
  value       = azurerm_kubernetes_cluster.main.node_resource_group
}

output "cluster_fqdn" {
  description = "FQDN of the AKS cluster's API server"
  value       = azurerm_kubernetes_cluster.main.fqdn
}

output "kubernetes_version" {
  description = "Kubernetes version running on the cluster"
  value       = azurerm_kubernetes_cluster.main.kubernetes_version
}

output "kube_config_raw" {
  description = "Raw kubeconfig for the cluster (use to authenticate kubectl)"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}
