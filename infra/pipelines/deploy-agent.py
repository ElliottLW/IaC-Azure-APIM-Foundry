"""
deploy-agent.py

Deploys (or updates) a Foundry Agent definition into an AI Foundry Project
using the Azure AI Agent Service data-plane REST API.

This script is intended to run as a post-Terraform step in CI/CD.
It reads agent configuration from environment variables which are populated
from `terraform output` in the pipeline.

Usage:
    python deploy-agent.py

Required environment variables:
    FOUNDRY_PROJECT_ENDPOINT    - Account endpoint (terraform output foundry_project_endpoint)
    FOUNDRY_PROJECT_ENDPOINTS   - JSON map of named endpoints from the project resource
                                  (terraform output -json foundry_project_endpoints)
    OPENAI_DEPLOYMENT_NAME      - GPT deployment name to back the agent
    AGENT_NAME                  - Name for the agent
    AGENT_INSTRUCTIONS          - System prompt for the agent
    AGENT_DESCRIPTION           - Description of the agent (optional)
"""

import os
import sys
import json
import logging

from azure.identity import DefaultAzureCredential
from azure.ai.projects import AIProjectClient

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
log = logging.getLogger(__name__)

# The new Foundry project endpoint key as returned by azurerm_cognitive_account_project.endpoints
_FOUNDRY_ENDPOINT_KEYS = [
    "Azure AI Foundry API",
    "Azure AI Foundry",
    "AI Foundry",
]


def require_env(name: str) -> str:
    value = os.environ.get(name)
    if not value:
        log.error("Required environment variable '%s' is not set.", name)
        sys.exit(1)
    return value


def resolve_project_endpoint() -> str:
    """Return the project-scoped endpoint for AIProjectClient.

    Prefers the named endpoint from FOUNDRY_PROJECT_ENDPOINTS (a JSON map
    exported by the Terraform azurerm_cognitive_account_project resource).
    Falls back to FOUNDRY_PROJECT_ENDPOINT (the cognitive account endpoint).
    """
    endpoints_json = os.environ.get("FOUNDRY_PROJECT_ENDPOINTS", "{}")
    try:
        endpoints: dict = json.loads(endpoints_json)
    except json.JSONDecodeError:
        endpoints = {}

    for key in _FOUNDRY_ENDPOINT_KEYS:
        if key in endpoints:
            log.info("Using project endpoint from key '%s': %s", key, endpoints[key])
            return endpoints[key].rstrip("/")

    if endpoints:
        # Log all available keys to aid debugging, then fall back
        log.warning(
            "None of the expected endpoint keys %s found in project endpoints map. "
            "Available keys: %s. Falling back to FOUNDRY_PROJECT_ENDPOINT.",
            _FOUNDRY_ENDPOINT_KEYS,
            list(endpoints.keys()),
        )

    fallback = require_env("FOUNDRY_PROJECT_ENDPOINT")
    log.info("Using fallback account endpoint: %s", fallback)
    return fallback.rstrip("/")


def main():
    project_endpoint   = resolve_project_endpoint()
    deployment_name    = require_env("OPENAI_DEPLOYMENT_NAME")
    agent_name         = require_env("AGENT_NAME")
    agent_instructions = require_env("AGENT_INSTRUCTIONS")
    agent_description  = os.environ.get("AGENT_DESCRIPTION", "")

    credential = DefaultAzureCredential()

    log.info("Connecting to Foundry project at '%s'...", project_endpoint)

    client = AIProjectClient(
        endpoint=project_endpoint,
        credential=credential,
    )

    # Check if an agent with this name already exists
    existing_agent = None
    for agent in client.agents.list_agents():
        if agent.name == agent_name:
            existing_agent = agent
            break

    if existing_agent:
        log.info("Agent '%s' already exists (id=%s) — updating...", agent_name, existing_agent.id)
        agent = client.agents.update_agent(
            agent_id=existing_agent.id,
            model=deployment_name,
            name=agent_name,
            description=agent_description,
            instructions=agent_instructions,
        )
        log.info("Agent updated successfully. id=%s", agent.id)
    else:
        log.info("Creating agent '%s'...", agent_name)
        agent = client.agents.create_agent(
            model=deployment_name,
            name=agent_name,
            description=agent_description,
            instructions=agent_instructions,
        )
        log.info("Agent created successfully. id=%s", agent.id)

    # Emit the agent ID for downstream pipeline steps
    print(json.dumps({"agent_id": agent.id, "agent_name": agent.name}))


if __name__ == "__main__":
    main()
