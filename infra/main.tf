# Provider Configuration
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }

    api_management {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted         = true
    }
  }

  subscription_id = "86a1d32d-b0bb-42bf-a08d-b1eb8aa7a774"
}

# Resource Group
resource "azurerm_resource_group" "lw_ai_platform" {
  name     = "rg-${local.resource_prefix}-platform-${local.resource_suffix}"
  location = var.location

  tags = local.common_tags
}
