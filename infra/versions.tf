# Terraform version constraints
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.6.0, < 5.0.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Partial backend config — static values only (no variable interpolation allowed).
  # The `key` (environment-specific state file) is passed via -backend-config in CI.
  # Run locally: terraform init -backend-config="key=apim-foundry/dev.tfstate"
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "sttfstateuksouth"
    container_name       = "tfstate"
    use_oidc             = true
  }
}
