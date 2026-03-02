---
name: azure-infra-modules
description: "Generate reusable Bicep modules for Azure resources following best practices. Use when creating infrastructure as code, defining Azure resources in Bicep, building reusable IaC modules, or setting up azure.yaml for azd. Triggers on: create Bicep, infrastructure code, IaC module, Azure resource definition, azd setup."
---

# Azure Infrastructure Modules

Generate production-ready Bicep modules for Azure resources with security, observability, and cost optimization built in.

## When to Use

- Creating new Azure infrastructure
- Adding resources to an existing deployment
- Setting up `azure.yaml` for Azure Developer CLI
- Building reusable Bicep module libraries

## Module Template

Every Bicep module follows this structure:

```bicep
// modules/{resource-type}.bicep
metadata description = 'Creates a {Resource Type} with monitoring and security.'

@description('Resource name')
param name string

@description('Azure region')
param location string = resourceGroup().location

@description('Tags for the resource')
param tags object = {}

@description('Log Analytics workspace ID for diagnostics')
param logAnalyticsWorkspaceId string = ''

resource myResource '...' = {
  name: name
  location: location
  tags: tags
  properties: {
    // Resource-specific properties
  }
}

// Diagnostic settings (when Log Analytics is provided)
resource diagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = if (!empty(logAnalyticsWorkspaceId)) {
  name: '${name}-diagnostics'
  scope: myResource
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [/* resource-specific logs */]
    metrics: [{ category: 'AllMetrics', enabled: true }]
  }
}

output id string = myResource.id
output name string = myResource.name
```

## Core Modules

### Compute
- `container-app.bicep` - Container Apps with scaling rules
- `function-app.bicep` - Azure Functions (consumption/premium)
- `static-web-app.bicep` - Static Web Apps with custom domain

### Data
- `cosmos-db.bicep` - Cosmos DB (serverless/provisioned)
- `storage-account.bicep` - Storage with lifecycle policies
- `redis-cache.bicep` - Azure Cache for Redis

### Security
- `managed-identity.bicep` - User-assigned managed identity
- `key-vault.bicep` - Key Vault with access policies
- `role-assignment.bicep` - RBAC role assignments

### Observability
- `app-insights.bicep` - Application Insights + Log Analytics
- `dashboard.bicep` - Azure Dashboard

### Networking
- `container-app-environment.bicep` - Container Apps Environment
- `front-door.bicep` - Azure Front Door CDN

## azure.yaml Template

```yaml
name: {product-name}
metadata:
  template: {product-name}@0.0.1

services:
  api:
    project: ./src/api
    host: containerapp
    language: {language}
  web:
    project: ./src/web
    host: staticwebapp
    language: js

infra:
  provider: bicep
  path: ./infra
```

## Naming Convention

All resources follow: `{product}-{env}-{type}-{region}`
Use abbreviations from [Azure naming conventions](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations).
