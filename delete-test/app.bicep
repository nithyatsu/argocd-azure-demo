extension radius

param environment string = '/planes/radius/local/resourceGroups/voting-azure/providers/Radius.Core/environments/azure'

resource app 'Radius.Core/applications@2025-08-01-preview' = {
  name: 'ns-delete-test'
  properties: {
    environment: environment
  }
}

resource secret 'Radius.Security/secrets@2025-08-01-preview' = {
  name: 'ns-delete-test-secret'
  properties: {
    environment: environment
    application: app.id
    data: {
      greeting: {
        value: 'hello'
      }
    }
  }
}
