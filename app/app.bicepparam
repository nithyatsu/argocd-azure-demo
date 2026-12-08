using 'app.bicep'

param environment = '/planes/radius/local/resourceGroups/voting-azure/providers/Radius.Core/environments/azure'
param postgresPassword = externalInput('radius.secretKeyRef', {
  name: 'voting-deployment-inputs'
  key: 'postgresPassword'
})
param redisImage = 'docker.io/library/redis:7.4-alpine@sha256:7f7d30b7fdd09467bac58198a1f166dd69789d348d4fe859cccb20e0cf287fbe'
param resultImage = 'ghcr.io/nithyatsu/example-voting-app-result@sha256:72c5c0d719c47c6319eb71178321892f5fe9636b0a020cfcd0d9d8d605c6c718'
param voteImage = 'ghcr.io/nithyatsu/example-voting-app-vote@sha256:6d3176cb888520966954e8a7acb8554ab3ede70a47bc8e8640ec5b5094da0e84'
param workerImage = 'ghcr.io/nithyatsu/example-voting-app-worker@sha256:394f35aec846fca7d77bb19f7c963d955a5637d9bf87399ff99a9775bb03ddbf'
