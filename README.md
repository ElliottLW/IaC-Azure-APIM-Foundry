# Azure API Management + AI Foundry Integration

This Terraform configuration deploys a **complete**, **self-contained**, enterprise-grade AI platform using Azure API Management as a gateway to Azure OpenAI, with AI Foundry Hub for advanced ML scenarios.

## 🏗️ Architecture

This solution creates a complete, production-ready stack including:
- **Virtual Network** with dedicated subnets for APIM, AI Foundry, and workloads
- **Azure API Management** (Developer SKU with External VNet, upgradeable to Premium v2 for Internal VNet)
- **Azure OpenAI** with GPT-4 and GPT-3.5-turbo deployments via Private Endpoint
- **AI Foundry Hub** for ML workspace capabilities
- **Private networking** with NSGs, service endpoints, and private endpoints
- **Monitoring** via Log Analytics and Application Insights
- **RBAC** with managed identities for secure service-to-service communication

### Key Features

- **🔒 Security First**
  - VNet integration (External mode for Developer, Internal for Premium)
  - Private Endpoint for Azure OpenAI
  - Service Endpoints for Storage, Key Vault, and Cognitive Services
  - Entra ID (Azure AD) JWT validation
  - IP filtering to workloads subnet only
  - Managed Identity authentication
  - NSG rules for network segmentation

- **🚦 Traffic Management**
  - Rate limiting: 1000 calls/min per IP
  - Daily quotas: 50k calls per team/subscription
  - WAF protection via APIM Premium (when upgraded)

- **📊 Observability**
  - Azure Monitor integration
  - Log Analytics for centralized logging
  - Application Insights for both APIM and AI services
  - Request tracing and diagnostics

## 📋 Prerequisites

- Azure subscription with appropriate permissions
- Terraform >= 1.5
- Azure CLI installed and authenticated
- **That's it!** Everything else is created automatically

## 🚀 Quick Start

1. **Authenticate to Azure**
   ```powershell
   az login
   az account set --subscription "YOUR_SUBSCRIPTION_NAME"
   ```

2. **Configure your environment**
   ```powershell
   # Copy the example file
   cp terraform.tfvars.example terraform.tfvars
   
   # Edit with your values (only 3 required: env, location, tenant_id)
   notepad terraform.tfvars
   ```

3. **Deploy the complete stack**
   ```powershell
   terraform init
   terraform plan
   terraform apply
   ```
   
   ⏱️ **Deployment time:** ~35-45 minutes (APIM provisioning is the longest step)

4. **Get your API endpoint and keys**
   ```powershell
   # API Gateway URL
   terraform output apim_gateway_url
   
   # Your subscription key
   terraform output -raw team_alpha_subscription_key
   
   # Azure OpenAI endpoint
   terraform output openai_endpoint
   ```

## 📁 Project Structure

```
.
├── README.md                    # This file
├── versions.tf                  # Terraform version constraints
├── main.tf                      # Core infrastructure (provider, resource group)
├── network.tf                   # VNet, subnets, NSGs, network security
├── foundry.tf                   # Azure OpenAI, AI Foundry Hub, private endpoints
├── apim-instance.tf             # API Management instance and diagnostics
├── apim-policies.tf             # APIM APIs, policies, products, subscriptions
├── monitoring.tf                # Log Analytics and Application Insights
├── iam.tf                       # RBAC role assignments
├── variables.tf                 # Input variable definitions
├── locals.tf                    # Local computed values
├── outputs.tf                   # Output values
├── terraform.tfvars.example     # Example configuration
└── .gitignore                   # Git ignore rules
```

## 🔧 Configuration

### Minimal Configuration

Only **3 values** required in `terraform.tfvars`:

```hcl
env       = "dev"
location  = "uksouth"
tenant_id = "your-tenant-id"  # Get with: az account show --query tenantId -o tsv
```

### Optional Customization

All other settings have sensible defaults. See [terraform.tfvars.example](terraform.tfvars.example) for:
- Network CIDR ranges (VNet, subnets)
- APIM SKU selection (Developer_1, Premiumv2_1)
- Rate limiting configuration
- Azure OpenAI model versions and capacity (TPM)
- Publisher information
- Custom tags

## 🔐 Security Architecture

### Network Security
- **VNet Segmentation**: 3 subnets (APIM, Foundry, Workloads)
- **NSG Rules**: Strict traffic control between subnets
- **Service Endpoints**: Secure access to Azure PaaS services
- **Private Endpoints**: Azure OpenAI accessible only via private IP

### APIM Integration Modes
- **Developer SKU**: External VNet mode (internet-accessible gateway, private backend access)
- **Premium/Premiumv2 SKU**: Internal VNet mode (fully private, no public exposure)

### Authentication & Authorization
- **JWT Validation**: Entra ID token verification
- **Managed Identity**: Service-to-service authentication without keys
- **Subscription Keys**: Per-team API access control
- **RBAC**: Least-privilege access using Azure roles

## 📊 What Gets Deployed

**~42 Azure Resources** including:
- **Networking**: VNet, 3 subnets, NSGs with security rules
- **API Gateway**: API Management instance (Developer/Premium SKU)
- **AI Services**: Azure OpenAI with GPT-4 and GPT-3.5-turbo deployments
- **AI Platform**: AI Foundry Hub (ML workspace)
- **Supporting Services**: Storage Account, Key Vault, Container Registry
- **Private Connectivity**: Private endpoints, private DNS zones
- **Monitoring**: Log Analytics, Application Insights
- **Security**: Managed identities, RBAC role assignments

## 🧪 Testing Your Deployment

```bash
# Get your configuration
APIM_URL=$(terraform output -raw apim_gateway_url)
SUB_KEY=$(terraform output -raw team_alpha_subscription_key)
DEPLOYMENT=$(terraform output -raw gpt4o_deployment_name)

# Get an Entra ID token (requires az CLI)
TOKEN=$(az account get-access-token --resource api://lw-ai-platform --query accessToken -o tsv)

# Test the API
curl -X POST "${APIM_URL}/chat/deployments/${DEPLOYMENT}/chat/completions?api-version=2024-02-01" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Ocp-Apim-Subscription-Key: $SUB_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "system", "content": "You are a helpful assistant."},
      {"role": "user", "content": "Hello! Tell me about Azure AI."}
    ],
    "max_tokens": 150
  }'
```

## 🗑️ Cleanup

To destroy all resources:

```powershell
terraform destroy
```

⚠️ **Note**: Some resources (APIM) may take 10-15 minutes to fully delete.

## 📈 Monitoring

Access monitoring through:
- Azure Monitor → API Management metrics
- Log Analytics → Request/response logs
- Application Insights → End-to-end tracing

## 🤝 Contributing

1. Follow Terraform best practices
2. Apply your changes
3. Test
4. Raise a PR and I'll approve :)

## 📚 Additional Resources

- [Azure API Management Documentation](https://learn.microsoft.com/azure/api-management/)
- [Azure OpenAI Service](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Foundry](https://learn.microsoft.com/azure/machine-learning/)
- [VNet Integration](https://learn.microsoft.com/azure/api-management/api-management-using-with-vnet)