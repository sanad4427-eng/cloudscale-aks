locals {
  common_tags = {
    Project     = "Final"
    StudentName = var.team_name
  }
}

# Resource group that holds the project resources
resource "azurerm_resource_group" "rg" {
  name     = "${var.team_name}-final-rg"
  location = var.location
  tags     = local.common_tags
}

# Container registry that stores the Docker images
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.common_tags
}

# Kubernetes cluster that runs the app
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "${var.team_name}-aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  dns_prefix          = "${var.team_name}-aks"
  sku_tier            = "Free"

  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.node_size
    os_disk_size_gb = 32
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Lets the cluster pull images from the registry without any password
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}
