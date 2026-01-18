# Azure API Management + AI Foundry Integration

This Terraform configuration deploys a secure, enterprise-grade AI platform using Azure API Management as a gateway to Azure AI Foundry Hub.

## 🏗️ Architecture

```
Internal Apps → APIM (Private VNet) → AI Foundry Hub (Private Endpoint)
                  ↓
            Monitoring & Analytics
```

### Key Features

- **🔒 Security First**
  - Entra ID (Azure AD) JWT validation
  - IP filtering to internal subnets only
  - Managed Identity authentication to AI Foundry
  - Private VNet integration

- **🚦 Traffic Management**
  - Rate limiting: 1000 calls/min per IP
  - Daily quotas: 50k calls per team/subscription
  - WAF protection via APIM Premium

- **📊 Observability**
  - Azure Monitor integration
  - Log Analytics for request tracing
  - Consumption dashboards

## 📋 Prerequisites

- Azure subscription with appropriate permissions
- Existing VNet with a subnet for APIM (minimum /27)
- AI Foundry Hub deployed
- Terraform >= 1.5

## 🚀 Quick Start

1. **Clone and configure**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Deploy**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

3. **Test the endpoint**
   ```bash
   # First, get your subscription key
   SUBSCRIPTION_KEY=$(terraform output -raw team_alpha_subscription_key)
   
   # Then make a test request
   curl -X POST "https://apim-lw-ai-dev.azure-api.net/chat/deployments/gpt-4o/chat/completions?api-version=2024-02-01" \
     -H "Authorization: Bearer $ENTRA_TOKEN" \
     -H "Ocp-Apim-Subscription-Key: $SUBSCRIPTION_KEY" \
     -H "Content-Type: application/json" \
     -d '{
       "messages": [
         {"role": "system", "content": "You are a helpful assistant."},
         {"role": "user", "content": "Hello!"}
       ],
       "max_tokens": 100
     }'
   ```

## 📁 Project Structure

```
.
├── README.md                    # This file
├── ARCHITECTURE.md              # Detailed architecture documentation
├── BEST_PRACTICES.md            # Terraform best practices guide
├── versions.tf                  # Terraform version constraints
├── main.tf                      # Core infrastructure (RG, APIM, monitoring)
├── apim.tf                      # API Management configuration
├── variables.tf                 # Input variable definitions
├── locals.tf                    # Local computed values
├── outputs.tf                   # Output values
├── terraform.tfvars.example     # Example configuration
└── .gitignore                   # Git ignore rules
```

## 🔧 Configuration

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `env` | Environment name | `prod`, `dev` |
| `tenant_id` | Azure Entra tenant ID | `12345678-1234-...` |
| `foundry_hub_endpoint` | AI Foundry endpoint | `my-hub.azure.com` |
| `internal_subnet_cidr` | Allowed CIDR range | `10.0.0.0/24` |
| `apim_subnet_id` | APIM subnet resource ID | `/subscriptions/.../subnets/apim` |
| `ai_foundry_resource_id` | AI Foundry resource ID | `/subscriptions/.../providers/...` |

## 🔐 Authentication Flow

1. **Client → APIM**: Entra ID JWT token in `Authorization` header
2. **APIM → Foundry**: Managed Identity with `Cognitive Services User` role
3. **Response**: Rate limit headers included

## 📊 Rate Limits

- **Per IP**: 1,000 requests/minute
- **Per Subscription**: 50,000 requests/day
- **HTTP 429** returned when limits exceeded

## 🛡️ Security Policies

The APIM policies enforce:
- ✅ JWT validation against Entra ID
- ✅ IP whitelist (internal subnets only)
- ✅ Rate limiting and quotas
- ✅ Managed identity authentication to backend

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