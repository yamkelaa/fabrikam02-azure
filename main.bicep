// main.bicep
// Deploys an App Service Plan (Basic tier) and a Web App
// Target resource group: rg-fab-day01
// Deploy with:
//   az deployment group create \
//     --resource-group rg-fab-day01 \
//     --template-file infra/main.bicep \
//     --parameters webAppName=<your-unique-name>

@description('Name of the Web App. Must be globally unique.')
param webAppName string

@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('App Service Plan SKU name (Basic tier).')
@allowed([
  'B1'
  'B2'
  'B3'
])
param appServicePlanSku string = 'B1'

@description('Runtime stack for the Web App.')
param linuxFxVersion string = 'NODE|20-lts'

@description('Environment tag applied to all resources.')
param environment string = 'dev'

var appServicePlanName = 'asp-fabrikam-${environment}'

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: appServicePlanSku
    tier: 'Basic'
  }
  kind: 'linux'
  properties: {
    reserved: true // required for Linux plans
  }
  tags: {
    environment: environment
    project: 'fabrikam-platform'
  }
}

resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: webAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      alwaysOn: true
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
    }
  }
  tags: {
    environment: environment
    project: 'fabrikam-platform'
  }
}

output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
output webAppName string = webApp.name
output appServicePlanId string = appServicePlan.id
