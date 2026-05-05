# Azure OpenAI
# Cognitive Services account, model deployments, private endpoint, and DNS.

# Cognitive Services Account for Azure OpenAI
resource "azurerm_cognitive_account" "openai" {
  name                          = "cog-openai-${local.resource_suffix}"
  location                      = azurerm_resource_group.lw_ai_platform.location
  resource_group_name           = azurerm_resource_group.lw_ai_platform.name
  kind                          = "OpenAI"
  sku_name                      = "S0"
  custom_subdomain_name         = "lw-ai-openai-${local.resource_suffix}"
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Azure OpenAI Deployment - GPT-4o (primary)
resource "azurerm_cognitive_deployment" "gpt4o" {
  name                 = var.gpt4o_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4o"
    version = "2024-08-06"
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

# Private Endpoint for OpenAI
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
