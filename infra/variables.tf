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

# Network Configuration
variable "vnet_address_space" {
  type        = string
  description = "Address space for the virtual network"
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_address_space, 0))
    error_message = "Must be a valid CIDR block"
  }
}

variable "apim_subnet_cidr" {
  type        = string
  description = "CIDR block for APIM subnet (minimum /27 required for Premium SKU)"
  default     = "10.0.1.0/27"

  validation {
    condition     = can(cidrhost(var.apim_subnet_cidr, 0))
    error_message = "Must be a valid CIDR block"
  }
}

variable "foundry_subnet_cidr" {
  type        = string
  description = "CIDR block for AI Foundry subnet"
  default     = "10.0.2.0/24"

  validation {
    condition     = can(cidrhost(var.foundry_subnet_cidr, 0))
    error_message = "Must be a valid CIDR block"
  }
}

variable "workloads_subnet_cidr" {
  type        = string
  description = "CIDR block for workloads/clients subnet"
  default     = "10.0.3.0/24"

  validation {
    condition     = can(cidrhost(var.workloads_subnet_cidr, 0))
    error_message = "Must be a valid CIDR block"
  }
}

# API Management Configuration
variable "apim_sku" {
  type        = string
  description = "APIM SKU name (Developer_1 for testing with External VNet, Premiumv2_1 for production with Internal VNet)"
  default     = "Developer_1"

  validation {
    condition     = can(regex("^(Developer|Premium|Premiumv2)_[0-9]+$", var.apim_sku))
    error_message = "Must be a valid APIM SKU (e.g., Developer_1, Premiumv2_1, Premium_1)"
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

# Azure OpenAI Model Deployments
variable "gpt4o_deployment_name" {
  type        = string
  description = "Deployment name for the GPT-4o model"
  default     = "gpt-4o"
}

variable "gpt4o_capacity" {
  type        = number
  description = "TPM (tokens per minute) capacity for GPT-4o (in thousands)"
  default     = 10
}

variable "gpt4o_mini_deployment_name" {
  type        = string
  description = "Deployment name for the GPT-4o-mini model"
  default     = "gpt-4o-mini"
}

variable "gpt4o_mini_capacity" {
  type        = number
  description = "TPM (tokens per minute) capacity for GPT-4o-mini (in thousands)"
  default     = 10
}

# AI Agent
variable "agent_name" {
  type        = string
  description = "Name of the AI Foundry agent"
  default     = "lw-ai-agent"
}

variable "agent_description" {
  type        = string
  description = "Description of the AI Foundry agent"
  default     = "L-W Tech AI assistant agent"
}

variable "agent_instructions" {
  type        = string
  description = "System instructions (system prompt) for the agent"
  default     = "You are a helpful AI assistant for L-W Tech. Answer questions clearly and concisely."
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
