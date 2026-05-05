# AI Foundry Agent
#
# Agent definitions (instructions, model, tools) are DATA-PLANE resources and
# have no ARM resource type. They cannot be deployed via Terraform or AzAPI.
#
# Agents must be created post-deployment using one of:
#   - Azure AI Foundry SDK (Python/JS)
#   - Azure AI Agent Service REST API
#   - A pipeline step (e.g. az rest or a Python script in /pipelines)
#
# The variables below are passed through as pipeline inputs.
# See /pipelines for the agent bootstrap scripts.
#
# Relevant endpoint:
#   https://<project>.services.ai.azure.com/api/projects/<project>/agents

