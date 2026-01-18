# Resource Group
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.lw_ai_platform.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.lw_ai_platform.location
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

output "application_insights_name" {
  description = "Application Insights instance name"
  value       = azurerm_application_insights.apim_insights.name
}

output "application_insights_instrumentation_key" {
  description = "Application Insights instrumentation key"
  value       = azurerm_application_insights.apim_insights.instrumentation_key
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "Application Insights connection string"
  value       = azurerm_application_insights.apim_insights.connection_string
  sensitive   = true
}

# Example curl command (requires manual substitution of sensitive values)
output "example_curl_command" {
  description = "Example curl command to test the API (replace YOUR_ENTRA_TOKEN and YOUR_SUBSCRIPTION_KEY)"
  value       = <<-EOT
    # Get your subscription key with: terraform output -raw team_alpha_subscription_key
    
    curl -X POST "${azurerm_api_management.lw_ai_gateway.gateway_url}/${azurerm_api_management_api.lw_foundry_chat.path}/deployments/gpt-4o/chat/completions?api-version=2024-02-01" \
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
