extension radius

@description('Published Kubernetes recipes matched to the reviewed Azure-AKS recipe pack.')
param kubeRecipesVersion string = '0c3eaf14e7acc074420e78fda4d66c51541a8145'

resource azureRecipePack 'Radius.Core/recipePacks@2025-08-01-preview' = {
  name: 'voting-azure'
  location: 'global'
  properties: {
    recipes: {
      'Radius.Compute/containers': {
        kind: 'bicep'
        source: 'ghcr.io/radius-project/kube-recipes/containers:${kubeRecipesVersion}'
      }
      'Radius.Security/secrets': {
        kind: 'bicep'
        source: 'ghcr.io/radius-project/kube-recipes/secrets:${kubeRecipesVersion}'
      }
      'Radius.Data/postgreSqlDatabases': {
        kind: 'bicep'
        source: 'mcr.microsoft.com/bicep/avm/res/db-for-postgre-sql/flexible-server:0.15.2'
        parameters: {
          name: 'pgsql-{{context.azure.resourceNameHash}}'
          // northcentralus has no Burstable capacity for this subscription.
          location: 'centralus'
          administratorLogin: '{{context.resource.properties.username}}'
          administratorLoginPassword: '{{context.resource.properties.password}}'
          authConfig: {
            activeDirectoryAuth: 'Enabled'
            passwordAuth: 'Enabled'
          }
          skuName: '{{context.resource.properties.size == "S" ? "Standard_B1ms" : "Standard_D2ds_v5"}}'
          tier: '{{context.resource.properties.size == "S" ? "Burstable" : "GeneralPurpose"}}'
          databases: [
            {
              name: '{{context.resource.properties.database}}'
            }
          ]
          version: '16'
          availabilityZone: -1
          highAvailability: 'Disabled'
          geoRedundantBackup: 'Disabled'
          storageSizeGB: 32
          publicNetworkAccess: 'Enabled'
          firewallRules: [
            {
              name: 'allow-all'
              startIpAddress: '0.0.0.0'
              endIpAddress: '255.255.255.255'
            }
          ]
          enableAdvancedThreatProtection: false
          enableTelemetry: false
          lock: {
            kind: 'None'
          }
          configurations: [
            {
              name: 'require_secure_transport'
              source: 'user-override'
              value: '{{context.resource.properties.tls == "optional" ? "OFF" : "ON"}}'
            }
          ]
        }
        outputs: {
          host: 'fqdn'
        }
      }
    }
  }
}

resource azureEnvironment 'Radius.Core/environments@2025-08-01-preview' = {
  name: 'azure'
  location: 'global'
  properties: {
    providers: {
      azure: {
        subscriptionId: '250f3bc8-9cd5-4fd8-acef-c29668099bd3'
        resourceGroupName: 'rg-argocd-radius-demo-app'
      }
      kubernetes: {
        namespace: 'voting-azure'
      }
    }
    recipePacks: [
      azureRecipePack.id
    ]
  }
}
