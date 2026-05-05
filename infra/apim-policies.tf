# APIM Product — groups the OpenAI API under a subscription-gated product
resource "azurerm_api_management_product" "ai_platform" {
  product_id            = "ai-platform"
  api_management_name   = azurerm_api_management.lw_ai_gateway.name
  resource_group_name   = azurerm_resource_group.lw_ai_platform.name
  display_name          = "AI Platform"
  description           = "Secure access to AI Foundry models for internal applications"
  subscription_required = true
  approval_required     = true
  published             = true

  subscriptions_limit = 50
}

# Link chat API to the product
resource "azurerm_api_management_product_api" "ai_platform_chat" {
  api_name            = azurerm_api_management_api.lw_foundry_chat.name
  product_id          = azurerm_api_management_product.ai_platform.product_id
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
}

# Default subscription for the AI Platform product
resource "azurerm_api_management_subscription" "team_alpha" {
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  product_id          = azurerm_api_management_product.ai_platform.id
  display_name        = "Team Alpha Subscription"
  state               = "active"
  allow_tracing       = true
}

# API policy: authenticate to Azure OpenAI using APIM's managed identity
resource "azurerm_api_management_api_policy" "lw_ai_minimal" {
  api_name            = azurerm_api_management_api.lw_foundry_chat.name
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  depends_on = [
    azurerm_api_management_api.lw_foundry_chat,
    azurerm_role_assignment.apim_to_openai
  ]

  xml_content = <<XML
<policies>
  <inbound>
    <base />
    <authentication-managed-identity resource="https://cognitiveservices.azure.com" />
  </inbound>
  <backend>
    <base />
  </backend>
  <outbound>
    <base />
  </outbound>
  <on-error>
    <base />
  </on-error>
</policies>
XML
}
