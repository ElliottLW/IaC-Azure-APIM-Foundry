# Azure AI Foundry (new experience)
# Uses azurerm_cognitive_account (kind = "AIServices") as the Foundry account and
# azurerm_cognitive_account_project for the project workspace.
# The legacy azurerm_ai_foundry / azurerm_ai_foundry_project approach is NOT used.
# OpenAI model deployments live in openai.tf (separate kind = "OpenAI" account).

# AI Foundry Account (Azure AI Services)
resource "azurerm_cognitive_account" "foundry" {
  name                          = "aai-${local.resource_prefix}-${local.resource_suffix}"
  location                      = azurerm_resource_group.lw_ai_platform.location
  resource_group_name           = azurerm_resource_group.lw_ai_platform.name
  kind                          = "AIServices"
  sku_name                      = "S0"
  custom_subdomain_name         = "lw-ai-foundry-${local.resource_suffix}"
  project_management_enabled    = true
  public_network_access_enabled = false

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# AI Foundry Project
resource "azurerm_cognitive_account_project" "project" {
  name                 = "aip-${local.resource_prefix}-${local.resource_suffix}"
  cognitive_account_id = azurerm_cognitive_account.foundry.id
  location             = azurerm_cognitive_account.foundry.location
  display_name         = "LW AI Platform - ${var.env}"
  description          = "AI Foundry Project for LW AI Platform (${var.env})"

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Private Endpoint for AI Foundry account
resource "azurerm_private_endpoint" "foundry" {
  name                = "pe-foundry-${local.resource_suffix}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  subnet_id           = azurerm_subnet.foundry.id

  private_service_connection {
    name                           = "psc-foundry-${local.resource_suffix}"
    private_connection_resource_id = azurerm_cognitive_account.foundry.id
    is_manual_connection           = false
    subresource_names              = ["account"]
  }

  tags = local.common_tags
}

# Private DNS Zone for AI Foundry / Cognitive Services
resource "azurerm_private_dns_zone" "foundry" {
  name                = "privatelink.cognitiveservices.azure.com"
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  tags = local.common_tags
}

# Link DNS zone to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "foundry" {
  name                  = "pdns-link-foundry-${local.resource_suffix}"
  resource_group_name   = azurerm_resource_group.lw_ai_platform.name
  private_dns_zone_name = azurerm_private_dns_zone.foundry.name
  virtual_network_id    = azurerm_virtual_network.ai_platform.id

  tags = local.common_tags
}

# DNS A Record for Foundry private endpoint
resource "azurerm_private_dns_a_record" "foundry" {
  name                = azurerm_cognitive_account.foundry.name
  zone_name           = azurerm_private_dns_zone.foundry.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  ttl                 = 300
  records             = [azurerm_private_endpoint.foundry.private_service_connection[0].private_ip_address]

  tags = local.common_tags
}
