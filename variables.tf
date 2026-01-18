# Environment and Location
variable "env" {
  type        = string
  description = "Environment name (e.g., prod, dev, staging)"

  validation {
    condition     = can(regex("^(prod|dev|staging|test)$", var.env))
    error_message = "Environment must be one of: prod, dev, staging, test"
  }
}

variable "location" {
  type        = string
  description = "Azure region for resources"
  default     = "uksouth"
}

# Azure Entra (AD) Configuration
variable "tenant_id" {
  type        = string
  description = "Azure Entra tenant ID for JWT validation"

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.tenant_id))
    error_message = "Tenant ID must be a valid GUID"
  }
}

# AI Foundry Configuration
variable "foundry_hub_endpoint" {
  type        = string
  description = "AI Foundry hub endpoint (e.g., my-foundry.openai.azure.com)"

  validation {
    condition     = can(regex("^[a-z0-9-]+\\..*\\.azure\\.com$", var.foundry_hub_endpoint))
    error_message = "Must be a valid Azure AI Foundry endpoint"
  }
}

variable "ai_foundry_resource_id" {
  type        = string
  description = "Full Azure resource ID of AI Foundry hub for RBAC assignment"

  validation {
    condition     = can(regex("^/subscriptions/.+/resourceGroups/.+/providers/.+", var.ai_foundry_resource_id))
    error_message = "Must be a valid Azure resource ID"
  }
}

# Network Configuration
variable "apim_subnet_id" {
  type        = string
  description = "Subnet ID for APIM VNet integration (minimum /27 required)"

  validation {
    condition     = can(regex("^/subscriptions/.+/virtualNetworks/.+/subnets/.+", var.apim_subnet_id))
    error_message = "Must be a valid Azure subnet resource ID"
  }
}

variable "internal_subnet_cidr" {
  type        = string
  description = "Internal subnet CIDR for IP filtering (allowed traffic source)"

  validation {
    condition     = can(cidrhost(var.internal_subnet_cidr, 0))
    error_message = "Must be a valid CIDR block (e.g., 10.0.0.0/24)"
  }
}

# API Management Configuration
variable "apim_sku" {
  type        = string
  description = "APIM SKU name (Premiumv2 recommended for VNet support)"
  default     = "Premiumv2_1"

  validation {
    condition     = can(regex("^(Developer|Premium|Premiumv2)_[0-9]+$", var.apim_sku))
    error_message = "Must be a valid APIM SKU (e.g., Premiumv2_1, Premium_1)"
  }
}

variable "publisher_name" {
  type        = string
  description = "API publisher organization name"
  default     = "L-W Tech AI Platform"
}

variable "publisher_email" {
  type        = string
  description = "API publisher contact email"
  default     = "platform@l-w.tech"

  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.publisher_email))
    error_message = "Must be a valid email address"
  }
}

# Rate Limiting Configuration
variable "rate_limit_calls" {
  type        = number
  description = "Maximum API calls per renewal period per IP"
  default     = 1000
}

variable "rate_limit_period" {
  type        = number
  description = "Rate limit renewal period in seconds"
  default     = 60
}

variable "quota_calls" {
  type        = number
  description = "Maximum API calls per day per subscription"
  default     = 50000
}

variable "quota_period" {
  type        = number
  description = "Quota renewal period in seconds (86400 = 1 day)"
  default     = 86400
}

# Tags
variable "tags" {
  type        = map(string)
  description = "Common tags to apply to all resources"
  default = {
    Project    = "AI Platform"
    ManagedBy  = "Terraform"
    CostCenter = "Engineering"
  }
}
