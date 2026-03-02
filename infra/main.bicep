targetScope = 'subscription'

@description('Name of the product')
param productName string

@description('Environment name (dev, staging, prod)')
param environmentName string

@description('Primary Azure region')
param location string

@description('Tags for all resources')
param tags object = {
  product: productName
  environment: environmentName
  managedBy: 'bicep'
}

// Resource Group
resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: '${productName}-${environmentName}-rg'
  location: location
  tags: tags
}

// Monitoring
module monitoring 'modules/app-insights.bicep' = {
  name: 'monitoring'
  scope: rg
  params: {
    name: '${productName}-${environmentName}-ai'
    location: location
    tags: tags
  }
}

// Container Apps Environment
module containerEnv 'modules/container-app-environment.bicep' = {
  name: 'container-env'
  scope: rg
  params: {
    name: '${productName}-${environmentName}-cae'
    location: location
    tags: tags
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsWorkspaceId
  }
}
