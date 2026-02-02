# Log Analytics Workspace for centralized monitoring
resource "azurerm_log_analytics_workspace" "apim_logs" {
  name                = "log-apim-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = local.common_tags
}

# Application Insights for APIM telemetry
resource "azurerm_application_insights" "apim_insights" {
  name                = "appi-apim-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  workspace_id        = azurerm_log_analytics_workspace.apim_logs.id
  application_type    = "web"

  tags = local.common_tags
}

# Application Insights for AI Foundry
resource "azurerm_application_insights" "foundry" {
  name                = "appi-foundry-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  workspace_id        = azurerm_log_analytics_workspace.apim_logs.id
  application_type    = "web"

  tags = local.common_tags
}
