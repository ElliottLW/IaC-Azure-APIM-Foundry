# Provider Configuration
# subscription_id is intentionally omitted here — it is supplied via the
# ARM_SUBSCRIPTION_ID environment variable in CI (GitHub Actions OIDC)
# and via `az login` locally.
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
}

provider "azapi" {}

provider "random" {}

# Resource Group
resource "azurerm_resource_group" "lw_ai_platform" {
  name     = "rg-${local.resource_prefix}-platform-${local.resource_suffix}"
  location = var.location

  tags = local.common_tags
}
