# Override defaults here.
# subscription_id can also be supplied via the ARM_SUBSCRIPTION_ID env var.
# subscription_id     = "00000000-0000-0000-0000-000000000000"

resource_group_name = "aks-group-sand-rg"
location            = "eastus"
cluster_name        = "aks-group-sand"
dns_prefix          = "aks-group-sand"
environment         = "sandbox"

node_vm_size        = "Standard_D2s_v3"
node_count          = 2
enable_auto_scaling = true
min_node_count      = 1
max_node_count      = 3
network_plugin      = "azure"
