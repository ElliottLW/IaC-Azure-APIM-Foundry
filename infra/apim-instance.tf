# API Management Instance
resource "azurerm_api_management" "lw_ai_gateway" {
  name                = "apim-lw-ai-${var.env}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  publisher_name  = var.publisher_name
  publisher_email = var.publisher_email

  sku_name = var.apim_sku

  # VNet integration: External for Developer, Internal for Premium SKUs
  virtual_network_type = startswith(var.apim_sku, "Developer") ? "External" : "Internal"
  
  virtual_network_configuration {
    subnet_id = azurerm_subnet.apim.id
  }

  # Managed Identity for authentication to Azure services
  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags

  depends_on = [
    azurerm_subnet_network_security_group_association.apim
  ]

  lifecycle {
    //prevent_destroy = true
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
