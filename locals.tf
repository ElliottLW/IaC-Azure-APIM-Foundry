# Local values for computed and derived configuration
locals {
  # Naming conventions
  resource_prefix = "lw-ai"
  resource_suffix = var.env

  # Common tags with environment override
  common_tags = merge(
    var.tags,
    {
      Environment = var.env
      Deployment  = "Terraform"
      Repository  = "ElliottLW/IaC-Azure-APIM-Foundry"
    }
  )

  # API Configuration
  openai_api_version = "2024-02-01"

  # Policy configuration
  rate_limit_config = {
    calls          = var.rate_limit_calls
    renewal_period = var.rate_limit_period
    counter_key    = "@(context.Request.IpAddress)"
  }

  quota_config = {
    calls          = var.quota_calls
    renewal_period = var.quota_period
    counter_key    = "@(context.Subscription?.Key ?? \"anonymous\")"
  }

  # JWT validation configuration
  jwt_config = {
    openid_config_url = "https://login.microsoftonline.com/${var.tenant_id}/v2.0/.well-known/openid-configuration"
    audience          = "api://lw-ai-platform"
  }

  # Cognitive Services configuration
  cognitive_services_resource = "https://cognitiveservices.azure.com"

  # CORS allowed origins (customize per environment)
  cors_allowed_origins = var.env == "prod" ? [
    "https://*.l-w.tech"
    ] : [
    "https://*.l-w.tech",
    "http://localhost:*"
  ]
}
