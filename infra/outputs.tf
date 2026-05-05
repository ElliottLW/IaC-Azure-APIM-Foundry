# Resource Group
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.lw_ai_platform.name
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

output "apim_principal_id" {
  description = "Managed Identity principal ID of APIM"
  value       = azurerm_api_management.lw_ai_gateway.identity[0].principal_id
}

output "chat_api_path" {
  description = "Full path to the chat completions API through APIM"
  value       = "${azurerm_api_management.lw_ai_gateway.gateway_url}/${azurerm_api_management_api.lw_foundry_chat.path}"
}

output "team_alpha_subscription_key" {
  description = "Primary subscription key for Team Alpha"
  value       = azurerm_api_management_subscription.team_alpha.primary_key
  sensitive   = true
}

# Azure OpenAI
output "openai_endpoint" {
  description = "Endpoint URL for Azure OpenAI"
  value       = azurerm_cognitive_account.openai.endpoint
}

output "gpt4o_deployment_name" {
  description = "Name of the GPT-4o deployment"
  value       = azurerm_cognitive_deployment.gpt4o.name
}

# AI Foundry
output "foundry_account_name" {
  description = "Name of the AI Foundry account"
  value       = azurerm_cognitive_account.foundry.name
}

output "foundry_project_name" {
  description = "Name of the AI Foundry Project"
  value       = azurerm_cognitive_account_project.project.name
}

output "foundry_project_endpoint" {
  description = "Endpoint of the AI Foundry account — used as the AIProjectClient endpoint in the agent deployment script."
  value       = azurerm_cognitive_account.foundry.endpoint
}

output "foundry_project_endpoints" {
  description = "All named endpoints exported by the AI Foundry Project (map of service name → URL). Use this to find the exact project-scoped endpoint for AIProjectClient."
  value       = azurerm_cognitive_account_project.project.endpoints
}

# Monitoring
output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.apim_logs.id
}
