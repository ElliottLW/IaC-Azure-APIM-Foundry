# Virtual Network for AI Platform
resource "azurerm_virtual_network" "ai_platform" {
  name                = "vnet-${local.resource_prefix}-${local.resource_suffix}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name
  address_space       = [var.vnet_address_space]

  tags = local.common_tags
}

# Subnet for API Management (requires /27 minimum for Premium SKU)
resource "azurerm_subnet" "apim" {
  name                 = "snet-apim"
  resource_group_name  = azurerm_resource_group.lw_ai_platform.name
  virtual_network_name = azurerm_virtual_network.ai_platform.name
  address_prefixes     = [var.apim_subnet_cidr]

  service_endpoints = [
    "Microsoft.CognitiveServices"
  ]
}

# Subnet for AI Foundry private endpoints
resource "azurerm_subnet" "foundry" {
  name                 = "snet-foundry"
  resource_group_name  = azurerm_resource_group.lw_ai_platform.name
  virtual_network_name = azurerm_virtual_network.ai_platform.name
  address_prefixes     = [var.foundry_subnet_cidr]

  service_endpoints = [
    "Microsoft.Storage",
    "Microsoft.KeyVault",
    "Microsoft.CognitiveServices"
  ]
}

# Subnet for general workloads and clients
resource "azurerm_subnet" "workloads" {
  name                 = "snet-workloads"
  resource_group_name  = azurerm_resource_group.lw_ai_platform.name
  virtual_network_name = azurerm_virtual_network.ai_platform.name
  address_prefixes     = [var.workloads_subnet_cidr]
}

# Network Security Group for APIM subnet
resource "azurerm_network_security_group" "apim" {
  name                = "nsg-apim-${local.resource_suffix}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  tags = local.common_tags
}

# NSG Rule: Allow HTTPS inbound from workloads subnet
resource "azurerm_network_security_rule" "apim_https_inbound" {
  name                        = "AllowHTTPSFromWorkloads"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = var.workloads_subnet_cidr
  destination_address_prefix  = var.apim_subnet_cidr
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow HTTPS inbound from Internet (for External VNet mode)
resource "azurerm_network_security_rule" "apim_https_internet" {
  name                        = "AllowHTTPSFromInternet"
  priority                    = 101
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "Internet"
  destination_address_prefix  = var.apim_subnet_cidr
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow APIM management endpoint
resource "azurerm_network_security_rule" "apim_management" {
  name                        = "AllowAPIMManagement"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3443"
  source_address_prefix       = "ApiManagement"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow Azure Load Balancer health probes
resource "azurerm_network_security_rule" "apim_health_probe" {
  name                        = "AllowAzureLoadBalancer"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "6390"
  source_address_prefix       = "AzureLoadBalancer"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow outbound HTTPS to Azure Storage
resource "azurerm_network_security_rule" "apim_storage_outbound" {
  name                        = "AllowStorageOutbound"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "Storage"
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow outbound SQL for monitoring
resource "azurerm_network_security_rule" "apim_sql_outbound" {
  name                        = "AllowSQLOutbound"
  priority                    = 110
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "1433"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "Sql"
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow outbound Key Vault
resource "azurerm_network_security_rule" "apim_keyvault_outbound" {
  name                        = "AllowKeyVaultOutbound"
  priority                    = 120
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "AzureKeyVault"
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# NSG Rule: Allow APIM to reach Foundry subnet (for private endpoint access)
resource "azurerm_network_security_rule" "apim_to_foundry_outbound" {
  name                        = "AllowAPIMToFoundryOutbound"
  priority                    = 130
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = var.apim_subnet_cidr
  destination_address_prefix  = var.foundry_subnet_cidr
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.apim.name
}

# Associate NSG with APIM subnet
resource "azurerm_subnet_network_security_group_association" "apim" {
  subnet_id                 = azurerm_subnet.apim.id
  network_security_group_id = azurerm_network_security_group.apim.id
}

# Network Security Group for Foundry subnet
resource "azurerm_network_security_group" "foundry" {
  name                = "nsg-foundry-${local.resource_suffix}"
  location            = azurerm_resource_group.lw_ai_platform.location
  resource_group_name = azurerm_resource_group.lw_ai_platform.name

  tags = local.common_tags
}

# NSG Rule: Allow APIM to access Foundry
resource "azurerm_network_security_rule" "foundry_from_apim" {
  name                        = "AllowAPIMToFoundry"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = var.apim_subnet_cidr
  destination_address_prefix  = var.foundry_subnet_cidr
  resource_group_name         = azurerm_resource_group.lw_ai_platform.name
  network_security_group_name = azurerm_network_security_group.foundry.name
}

# Associate NSG with Foundry subnet
resource "azurerm_subnet_network_security_group_association" "foundry" {
  subnet_id                 = azurerm_subnet.foundry.id
  network_security_group_id = azurerm_network_security_group.foundry.id
}
