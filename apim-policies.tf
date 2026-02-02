# Security & Throttling Policy - Commented out due to Azure validation issues
# Enable manually via Azure Portal after deployment if needed
/*
resource "azurerm_api_management_api_policy" "lw_ai_secure_throttle" {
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
    <base/>
    
    <!-- Set backend to Azure OpenAI -->
    <set-backend-service base-url="${azurerm_cognitive_account.openai.endpoint}openai/" />
    
    <!-- Ensure api-version is set for Azure OpenAI compatibility -->
    <set-query-parameter name="api-version" exists-action="skip">
      <value>2024-02-01</value>
    </set-query-parameter>
    
    <!-- Managed Identity authentication to Azure OpenAI -->
    <authentication-managed-identity resource="${local.cognitive_services_resource}" />
    
    <!-- Entra ID JWT validation -->
    <validate-jwt header-name="Authorization" failed-validation-httpcode="401" failed-validation-error-message="Unauthorized: Invalid or missing JWT token">
      <openid-config url="${local.jwt_config.openid_config_url}" />
      <audiences>
        <audience>${local.jwt_config.audience}</audience>
      </audiences>
      <required-claims>
        <claim name="aud" match="any">
          <value>${local.jwt_config.audience}</value>
        </claim>
      </required-claims>
    </validate-jwt>
    
    <!-- IP filter: Allow only from workloads subnet -->
    <ip-filter action="allow">
      <address>${var.workloads_subnet_cidr}</address>
    </ip-filter>
    
    <!-- Rate limiting per IP -->
    <rate-limit-by-key calls="${local.rate_limit_config.calls}" 
                       renewal-period="${local.rate_limit_config.renewal_period}" 
                       counter-key="${local.rate_limit_config.counter_key}" 
                       increment-condition="@(context.Response.StatusCode >= 200 &amp;&amp; context.Response.StatusCode &lt; 300)" />
    
    <!-- Daily quota per subscription/team -->
    <quota-by-key calls="${local.quota_config.calls}" 
                  renewal-period="${local.quota_config.renewal_period}" 
                  counter-key="${local.quota_config.counter_key}" 
                  increment-condition="@(context.Response.StatusCode >= 200 &amp;&amp; context.Response.StatusCode &lt; 300)" />
    
    <!-- Add request tracking headers -->
    <set-header name="X-Request-Id" exists-action="override">
      <value>@(context.RequestId)</value>
    </set-header>
    
    <set-header name="X-Forwarded-For" exists-action="append">
      <value>@(context.Request.IpAddress)</value>
    </set-header>
    
    <!-- Remove subscription key before forwarding -->
    <set-header name="Ocp-Apim-Subscription-Key" exists-action="delete" />
  </inbound>
  
  <backend>
    <base/>
  </backend>
  
  <outbound>
    <base/>
    
    <!-- Add rate limit headers to response -->
    <set-header name="X-RateLimit-Limit" exists-action="override">
      <value>${local.rate_limit_config.calls}</value>
    </set-header>
    
    <set-header name="X-Quota-Limit" exists-action="override">
      <value>${local.quota_config.calls}</value>
    </set-header>
    
    <!-- Add environment info -->
    <set-header name="X-Environment" exists-action="override">
      <value>${var.env}</value>
    </set-header>
    
    <!-- CORS for browser clients -->
    <cors allow-credentials="true">
      <allowed-origins>
        <origin>https://*.l-w.tech</origin>
      </allowed-origins>
      <allowed-methods>
        <method>POST</method>
        <method>GET</method>
        <method>OPTIONS</method>
      </allowed-methods>
      <allowed-headers>
        <header>*</header>
      </allowed-headers>
      <expose-headers>
        <header>X-RateLimit-Limit</header>
        <header>X-Quota-Limit</header>
      </expose-headers>
    </cors>
  </outbound>
  
  <on-error>
    <base/>
    
    <!-- Custom error response -->
    <set-body>@{
      return new JObject(
        new JProperty("error", new JObject(
          new JProperty("code", context.LastError.Source),
          new JProperty("message", context.LastError.Message),
          new JProperty("requestId", context.RequestId)
        ))
      ).ToString();
    }</set-body>
    
    <set-header name="Content-Type" exists-action="override">
      <value>application/json</value>
    </set-header>
  </on-error>
</policies>
XML
}
*/

# Named Values for sensitive configuration
resource "azurerm_api_management_named_value" "tenant_id" {
  name                = "tenant-id"
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  display_name        = "tenant-id"
  value               = var.tenant_id
  secret              = true
}

# Example Product (for grouping APIs)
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

# Link API to Product
resource "azurerm_api_management_product_api" "ai_platform_chat" {
  api_name            = azurerm_api_management_api.lw_foundry_chat.name
  product_id          = azurerm_api_management_product.ai_platform.product_id
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
}

# Example Subscription for a team
resource "azurerm_api_management_subscription" "team_alpha" {
  api_management_name = azurerm_api_management.lw_ai_gateway.name
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  product_id          = azurerm_api_management_product.ai_platform.id
  display_name        = "Team Alpha Subscription"
  state               = "active"
  allow_tracing       = true
}

# Minimal API policy for testing - just managed identity auth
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
