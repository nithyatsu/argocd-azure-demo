using 'app.bicep'

var registry = readEnvironmentVariable('ARGOCD_ENV_REGISTRY')

param environment = '/planes/radius/local/resourceGroups/platform/providers/Radius.Core/environments/${readEnvironmentVariable('ARGOCD_ENV_RADIUS_ENV')}'
param voteImage = '${registry}/voting/vote:${readEnvironmentVariable('ARGOCD_ENV_VOTE_TAG')}'
param resultImage = '${registry}/voting/result:${readEnvironmentVariable('ARGOCD_ENV_RESULT_TAG')}'
param workerImage = '${registry}/voting/worker:${readEnvironmentVariable('ARGOCD_ENV_WORKER_TAG')}'
param redisImage = '${registry}/library/redis:7.4-alpine'
param dbSize = readEnvironmentVariable('ARGOCD_ENV_DB_SIZE', 'S')

// Secret "voting-db" in namespace "voting", provisioned per cluster by the platform's secret tooling
param postgresPassword = externalInput('radius.secretKeyRef', {
  name: 'voting-db'
  key: 'password'
})
