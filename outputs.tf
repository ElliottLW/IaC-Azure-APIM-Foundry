# Resource Group
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.lw_ai_platform.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.lw_ai_platform.location
}

# Network
output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.ai_platform.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.ai_platform.id
}

output "apim_subnet_id" {
  description = "ID of the APIM subnet"
  value       = azurerm_subnet.apim.id
}

output "foundry_subnet_id" {
  description = "ID of the Foundry subnet"
  value       = azurerm_subnet.foundry.id
}

output "workloads_subnet_id" {
  description = "ID of the workloads subnet"
  value       = azurerm_subnet.workloads.id
}

# API Management
output "apim_name" {
  description = "Name of the API Management instance"
  value       = azurerm_api_management.lw_ai_gateway.name
}

output "apim_gateway_url" {
  description = "Gateway URL for API Management"
  value       = azurerm_api_management.lw_ai_gateway.gateway_url
}

output "apim_private_ip_addresses" {
  description = "Private IP addresses of APIM (internal VNet)"
  value       = azurerm_api_management.lw_ai_gateway.private_ip_addresses
}

output "apim_principal_id" {
  description = "Managed Identity principal ID of APIM"
  value       = azurerm_api_management.lw_ai_gateway.identity[0].principal_id
}

# Azure OpenAI
output "openai_name" {
  description = "Name of the Azure OpenAI account"
  value       = azurerm_cognitive_account.openai.name
}

output "openai_endpoint" {
  description = "Endpoint URL for Azure OpenAI"
  value       = azurerm_cognitive_account.openai.endpoint
}

output "openai_primary_key" {
  description = "Primary key for Azure OpenAI (use managed identity instead where possible)"
  value       = azurerm_cognitive_account.openai.primary_access_key
  sensitive   = true
}

output "gpt4o_deployment_name" {
  description = "Name of the GPT-4o deployment"
  value       = azurerm_cognitive_deployment.gpt4o.name
}

output "gpt4o_mini_deployment_name" {
  description = "Name of the GPT-4o-mini deployment"
  value       = azurerm_cognitive_deployment.gpt4o_mini.name
}

# AI Foundry Hub (temporarily disabled)
# output "foundry_hub_name" {
#   description = "Name of the AI Foundry Hub"
#   value       = azurerm_machine_learning_workspace.foundry_hub.name
# }

# output "foundry_hub_id" {
#   description = "ID of the AI Foundry Hub"
#   value       = azurerm_machine_learning_workspace.foundry_hub.id
# }

# API Configuration
output "chat_api_path" {
  description = "Path to the chat completions API"
  value       = "${azurerm_api_management.lw_ai_gateway.gateway_url}/${azurerm_api_management_api.lw_foundry_chat.path}"
}

output "chat_api_name" {
  description = "Name of the chat API"
  value       = azurerm_api_management_api.lw_foundry_chat.display_name
}

# Subscription Keys
output "team_alpha_subscription_key" {
  description = "Primary subscription key for Team Alpha"
  value       = azurerm_api_management_subscription.team_alpha.primary_key
  sensitive   = true
}

output "team_alpha_subscription_id" {
  description = "Subscription ID for Team Alpha"
  value       = azurerm_api_management_subscription.team_alpha.id
}

# Monitoring
output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.apim_logs.id
}

output "application_insights_apim_name" {
  description = "Application Insights instance name for APIM"
  value       = azurerm_application_insights.apim_insights.name
}

output "application_insights_foundry_name" {
  description = "Application Insights instance name for Foundry"
  value       = azurerm_application_insights.foundry.name
}

# Example curl command (requires manual substitution of sensitive values)
output "example_curl_command" {
  description = "Example curl command to test the API (replace YOUR_ENTRA_TOKEN and YOUR_SUBSCRIPTION_KEY)"
  value       = <<-EOT
    # Get your subscription key with: terraform output -raw team_alpha_subscription_key
    
    curl -X POST "${azurerm_api_management.lw_ai_gateway.gateway_url}/${azurerm_api_management_api.lw_foundry_chat.path}/deployments/${azurerm_cognitive_deployment.gpt4o.name}/chat/completions?api-version=2024-02-01" \
      -H "Authorization: Bearer YOUR_ENTRA_TOKEN" \
      -H "Ocp-Apim-Subscription-Key: YOUR_SUBSCRIPTION_KEY" \
      -H "Content-Type: application/json" \
      -d '{
        "messages": [
          {"role": "system", "content": "You are a helpful assistant."},
          {"role": "user", "content": "Hello, how are you?"}
        ],
        "max_tokens": 100
      }'
  EOT
}

