# Deploying an AKS Cluster with Terraform

This directory provisions an [Azure Kubernetes Service (AKS)](https://learn.microsoft.com/azure/aks/)
cluster using Terraform. It creates a resource group, an AKS cluster with a
system-assigned managed identity, and a default (system) node pool with optional
cluster autoscaling.

---

## Files

```
aks/
├── main.tf           # Provider, resource group, and AKS cluster
├── variables.tf      # Input variable declarations
├── outputs.tf        # Values displayed after deployment (incl. kubeconfig)
└── terraform.tfvars  # Your actual variable values
```

---

## Prerequisites

1. [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.3.0
2. An Azure subscription
3. Authentication to Azure. Any of the following works:
   - **Azure CLI** (best for local dev): `az login`, then optionally
     `az account set --subscription <id>`
   - **Service principal** (best for CI): export these environment variables
     - `ARM_CLIENT_ID`
     - `ARM_CLIENT_SECRET`
     - `ARM_TENANT_ID`
     - `ARM_SUBSCRIPTION_ID`

The subscription can be set via the `subscription_id` variable or the
`ARM_SUBSCRIPTION_ID` environment variable.

---

## Usage

Run all commands from this `aks/` directory:

```bash
# 1. Download the azurerm provider
terraform init

# 2. Check formatting and validate the configuration (no credentials needed)
terraform fmt -check
terraform validate

# 3. Preview the changes (requires Azure authentication)
terraform plan

# 4. Create the cluster (requires Azure authentication)
terraform apply
```

### Connect to the cluster

After `apply`, fetch credentials for `kubectl`:

```bash
# Using the Azure CLI
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw cluster_name)

# Or write the raw kubeconfig from Terraform outputs
terraform output -raw kube_config_raw > ~/.kube/aks-config
export KUBECONFIG=~/.kube/aks-config

kubectl get nodes
```

### Tear down

```bash
terraform destroy
```

---

## Key Variables

| Variable | Default | Description |
|---|---|---|
| `resource_group_name` | `aks-group-sand-rg` | Resource group for the cluster |
| `location` | `eastus` | Azure region |
| `cluster_name` | `aks-group-sand` | AKS cluster name |
| `dns_prefix` | `aks-group-sand` | DNS prefix for the API server |
| `kubernetes_version` | `null` (AKS default) | Kubernetes version |
| `node_vm_size` | `Standard_D2s_v3` | VM size for nodes |
| `node_count` | `2` | Initial node count |
| `enable_auto_scaling` | `true` | Enable the cluster autoscaler |
| `min_node_count` / `max_node_count` | `1` / `3` | Autoscaler bounds |
| `network_plugin` | `azure` | CNI plugin (`azure` or `kubenet`) |

Override any of these in `terraform.tfvars` or with `-var` flags.

> **Note:** `terraform plan`/`apply` create real, billable Azure resources.
> Only run them against a subscription you control.
