# AI Foundry Chat Completions API
resource "azurerm_api_management_api" "lw_foundry_chat" {
  name                = "foundry-chat-models"
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  revision            = "1"

  display_name = "Azure OpenAI Chat Models"
  description  = "Secure access to Azure OpenAI chat completion models (GPT-4o, GPT-4o-mini)"
  path         = "chat"
  protocols    = ["https"]
  
  service_url = "${azurerm_cognitive_account.openai.endpoint}openai"

  subscription_required = true
  subscription_key_parameter_names {
    header = "Ocp-Apim-Subscription-Key"
    query  = "subscription-key"
  }

  # Use Azure OpenAI API specification
  import {
    content_format = "openapi+json"
    content_value = jsonencode({
      openapi = "3.0.0"
      info = {
        title   = "Azure OpenAI API"
        version = "2024-02-01"
      }
      servers = [{
        url = "https://example.openai.azure.com/openai"
      }]
      paths = {
        "/deployments/{deployment-id}/chat/completions" = {
          post = {
            operationId = "ChatCompletions_Create"
            parameters = [{
              name     = "deployment-id"
              in       = "path"
              required = true
              schema   = { type = "string" }
              }, {
              name     = "api-version"
              in       = "query"
              required = true
              schema   = { type = "string" }
            }]
            responses = {
              "200" = { description = "OK" }
            }
          }
        }
      }
    })
  }
}
