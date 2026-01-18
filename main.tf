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
}

# Resource Group
resource "azurerm_resource_group" "lw_ai_platform" {
  name     = "rg-${local.resource_prefix}-platform-${local.resource_suffix}"
  location = var.location

  tags = local.common_tags
}

# Log Analytics Workspace for monitoring
resource "azurerm_log_analytics_workspace" "apim_logs" {
  name                = "log-apim-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = local.common_tags
}

# Application Insights for detailed telemetry
resource "azurerm_application_insights" "apim_insights" {
  name                = "appi-apim-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  workspace_id        = azurerm_log_analytics_workspace.apim_logs.id
  application_type    = "web"

  tags = local.common_tags
}

# API Management Instance
resource "azurerm_api_management" "lw_ai_gateway" {
  name                = "apim-lw-ai-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  publisher_name  = var.publisher_name
  publisher_email = var.publisher_email

  sku_name = var.apim_sku

  # Internal VNet integration for security
  virtual_network_type = "Internal"
  virtual_network_configuration {
    subnet_id = var.apim_subnet_id
  }

  # Managed Identity for authentication to AI Foundry
  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      # Ignore changes to hostname configuration as it may be managed outside Terraform
      hostname_configuration,
    ]
  }
}

# Link APIM to Application Insights
resource "azurerm_api_management_logger" "apim_app_insights" {
  name                = "apim-logger-${var.env}"
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  application_insights {
    instrumentation_key = azurerm_application_insights.apim_insights.instrumentation_key
  }
}

# APIM Diagnostic Settings
resource "azurerm_api_management_diagnostic" "api_diagnostics" {
  identifier               = "applicationinsights"
  api_management_name      = azurerm_api_management.lw_ai_gateway.name
  resource_group_name      = azurerm_resource_group.lw_ai_platform.name
  api_management_logger_id = azurerm_api_management_logger.apim_app_insights.id

  sampling_percentage       = 100.0
  always_log_errors         = true
  log_client_ip             = true
  verbosity                 = "information"
  http_correlation_protocol = "W3C"

  frontend_request {
    body_bytes     = 8192
    headers_to_log = ["Authorization", "Content-Type"]
  }

  frontend_response {
    body_bytes     = 8192
    headers_to_log = ["Content-Type", "X-RateLimit-Remaining"]
  }

  backend_request {
    body_bytes     = 8192
    headers_to_log = ["Authorization", "Content-Type"]
  }

  backend_response {
    body_bytes     = 8192
    headers_to_log = ["Content-Type", "X-RateLimit-Remaining"]
  }
}

# Grant APIM Managed Identity access to AI Foundry
resource "azurerm_role_assignment" "apim_to_foundry" {
  scope                = var.ai_foundry_resource_id
  role_definition_name = "Cognitive Services User"
  principal_id         = azurerm_api_management.lw_ai_gateway.identity[0].principal_id

  skip_service_principal_aad_check = true

  depends_on = [
    azurerm_api_management.lw_ai_gateway
  ]
}

# Grant APIM access to Log Analytics
resource "azurerm_role_assignment" "apim_to_logs" {
  scope                = azurerm_log_analytics_workspace.apim_logs.id
  role_definition_name = "Log Analytics Contributor"
  principal_id         = azurerm_api_management.lw_ai_gateway.identity[0].principal_id

  skip_service_principal_aad_check = true

  depends_on = [
    azurerm_api_management.lw_ai_gateway
  ]
}
