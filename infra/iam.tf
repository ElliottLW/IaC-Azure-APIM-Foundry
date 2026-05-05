# Role-Based Access Control (RBAC) Assignments

# Grant APIM Managed Identity access to Azure OpenAI
resource "azurerm_role_assignment" "apim_to_openai" {
  scope                = azurerm_cognitive_account.openai.id
  role_definition_name = "Cognitive Services OpenAI User"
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

# Grant AI Foundry Hub access to Azure OpenAI (commented out - ML workspace disabled)
 resource "azurerm_role_assignment" "foundry_to_openai" {
   scope                = azurerm_cognitive_account.openai.id
   role_definition_name = "Cognitive Services OpenAI User"
   principal_id         = azurerm_machine_learning_workspace.foundry_hub.identity[0].principal_id

   skip_service_principal_aad_check = true
 }
