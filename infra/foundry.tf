# Azure AI Foundry Infrastructure
# This configuration deploys Azure Container Registry, Key Vault, 
# Storage Account, and Azure OpenAI for the AI platform

resource "random_string" "unique" {
  length  = 6
  special = false
  upper   = false
  numeric = true
}

# Storage Account for AI Foundry Hub
resource "azurerm_storage_account" "foundry" {
  name                     = "st${replace(local.resource_prefix, "-", "")}${local.resource_suffix}"
  resource_group_name      = azurerm_resource_group.lw_ai_platform.name
  location                 = azurerm_resource_group.lw_ai_platform.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  # Security settings
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true

  # Network rules
  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.foundry.id]
  }

  tags = local.common_tags
}

# Key Vault for AI Foundry secrets
resource "azurerm_key_vault" "foundry" {
  name                       = "kv-${local.resource_prefix}-${local.resource_suffix}"
  location                   = azurerm_resource_group.lw_ai_platform.location
  resource_group_name        = azurerm_resource_group.lw_ai_platform.name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  # Network ACLs
  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    virtual_network_subnet_ids = [azurerm_subnet.foundry.id]
  }

  tags = local.common_tags
}

# Container Registry for AI Foundry (optional but recommended)
resource "azurerm_container_registry" "foundry" {
  name                = "cr${replace(local.resource_prefix, "-", "")}${local.resource_suffix}${random_string.unique.result}"
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  location            = azurerm_resource_group.lw_ai_platform.location
  sku                 = "Premium"
  admin_enabled       = false

  # Network rules
  network_rule_set {
    default_action = "Deny"
  }

  lifecycle {
    ignore_changes = [name]
  }

  tags = local.common_tags
}

# AI Foundry Hub (Azure Machine Learning Workspace)
# ML Workspace temporarily disabled due to pending delete operation
 resource "azurerm_machine_learning_workspace" "foundry_hub" {
   name                          = "mlw-${local.resource_prefix}-hub-${local.resource_suffix}"
   location                      = azurerm_resource_group.lw_ai_platform.location
   resource_group_name           = azurerm_resource_group.lw_ai_platform.name
   application_insights_id       = azurerm_application_insights.foundry.id
   key_vault_id                  = azurerm_key_vault.foundry.id
   storage_account_id            = azurerm_storage_account.foundry.id
   container_registry_id         = azurerm_container_registry.foundry.id
   public_network_access_enabled = false
   sku_name                      = "Basic"

   identity {
     type = "SystemAssigned"
   }

   lifecycle {
     ignore_changes = [tags]
   }

   tags = local.common_tags
 }

# Cognitive Services Account for Azure OpenAI
resource "azurerm_cognitive_account" "openai" {
  name                          = "cog-openai-${local.resource_suffix}"
  location                      = azurerm_resource_group.lw_ai_platform.location
  resource_group_name           = azurerm_resource_group.lw_ai_platform.name
  kind                          = "OpenAI"
  sku_name                      = "S0"
  custom_subdomain_name         = "lw-ai-openai-${local.resource_suffix}"
  public_network_access_enabled = true  # Enable public access with VNet rules

  network_acls {
    default_action = "Deny"
    virtual_network_rules {
      subnet_id                            = azurerm_subnet.foundry.id
      ignore_missing_vnet_service_endpoint = false
    }
    virtual_network_rules {
      subnet_id                            = azurerm_subnet.apim.id
      ignore_missing_vnet_service_endpoint = false
    }
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Azure OpenAI Deployment - GPT-4o-mini (latest available model)
resource "azurerm_cognitive_deployment" "gpt4o" {
  name                 = var.gpt4o_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4o-mini"
    version = "2024-07-18"
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.gpt4o_capacity
  }

  rai_policy_name        = "Microsoft.Default"
  version_upgrade_option = "OnceNewDefaultVersionAvailable"
}

# Azure OpenAI Deployment - GPT-4o-mini (secondary)
resource "azurerm_cognitive_deployment" "gpt4o_mini" {
  name                 = var.gpt4o_mini_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4o-mini"
    version = "2024-07-18"
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.gpt4o_mini_capacity
  }

  rai_policy_name        = "Microsoft.Default"
  version_upgrade_option = "OnceNewDefaultVersionAvailable"

  depends_on = [azurerm_cognitive_deployment.gpt4o]
}

# Private Endpoint for Cognitive Services
resource "azurerm_private_endpoint" "openai" {
  name                = "pe-openai-${local.resource_suffix}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  subnet_id           = azurerm_subnet.foundry.id

  private_service_connection {
    name                           = "psc-openai-${local.resource_suffix}"
    private_connection_resource_id = azurerm_cognitive_account.openai.id
    is_manual_connection           = false
    subresource_names              = ["account"]
  }

  tags = local.common_tags
}

# Private DNS Zone for OpenAI
resource "azurerm_private_dns_zone" "openai" {
  name                = "privatelink.openai.azure.com"
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  tags = local.common_tags
}

# Link Private DNS Zone to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "openai" {
  name                  = "pdns-link-openai-${local.resource_suffix}"
  resource_group_name   = azurerm_resource_group.lw_ai_platform.name
  private_dns_zone_name = azurerm_private_dns_zone.openai.name
  virtual_network_id    = azurerm_virtual_network.ai_platform.id

  tags = local.common_tags
}

# DNS A Record for OpenAI Private Endpoint
resource "azurerm_private_dns_a_record" "openai" {
  name                = azurerm_cognitive_account.openai.name
  zone_name           = azurerm_private_dns_zone.openai.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  ttl                 = 300
  records             = [azurerm_private_endpoint.openai.private_service_connection[0].private_ip_address]

  tags = local.common_tags
}
