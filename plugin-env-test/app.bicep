extension radius

param environment string

@secure()
param postgresPassword string

param redisImage string
param resultImage string
param voteImage string
param workerImage string

@allowed(['S', 'M'])
param dbSize string = 'S'

resource votingApp 'Radius.Core/applications@2025-08-01-preview' = {
  name: 'argocd-azure-demo'
  properties: {
    environment: environment
  }
}

resource postgresDb1 'Radius.Data/postgreSqlDatabases@2025-08-01-preview' = {
  name: 'db1'
  properties: {
    environment: environment
    application: votingApp.id
    username: 'myadmin'
    password: postgresPassword
    database: 'votes'
    size: dbSize
    tls: 'required'
    codeReference: 'https://github.com/nithyatsu/example-voting-app/blob/047c81d1f93c53cad6074db9ad525bf37a541178/worker/Program.cs#L111'
  }
}

resource postgresSecret 'Radius.Security/secrets@2025-08-01-preview' = {
  name: 'postgres-secret'
  properties: {
    environment: environment
    application: votingApp.id
    data: {
      password: {
        value: postgresPassword
      }
    }
    codeReference: 'app/app.bicep'
  }
}

resource voteContainer 'Radius.Compute/containers@2025-08-01-preview' = {
  name: 'vote'
  properties: {
    environment: environment
    application: votingApp.id
    containers: {
      redis: {
        image: redisImage
      }
      vote: {
        image: voteImage
        ports: {
          web: {
            containerPort: 80
          }
        }
        env: {
          OPTION_A: {
            value: 'Cats'
          }
          OPTION_B: {
            value: 'Dogs'
          }
          REDIS_HOST: {
            value: 'localhost'
          }
          REDIS_PORT: {
            value: '6379'
          }
        }
      }
      worker: {
        image: workerImage
        env: {
          REDIS_HOST: {
            value: 'localhost'
          }
          REDIS_PORT: {
            value: '6379'
          }
          POSTGRES_HOST: {
            value: postgresDb1.properties.host
          }
          POSTGRES_PORT: {
            value: '5432'
          }
          POSTGRES_USER: {
            value: postgresDb1.properties.username
          }
          POSTGRES_PASSWORD: {
            valueFrom: {
              secretKeyRef: {
                secretName: postgresSecret.name
                key: 'password'
              }
            }
          }
          POSTGRES_DB: {
            value: postgresDb1.properties.database
          }
          POSTGRES_SSLMODE: {
            value: 'Require'
          }
        }
      }
    }
    connections: {
      postgresdb: {
        disableDefaultEnvVars: true
        source: postgresDb1.id
      }
    }
    codeReference: 'https://github.com/nithyatsu/example-voting-app/blob/047c81d1f93c53cad6074db9ad525bf37a541178/vote/app.py#L26'
  }
}

resource resultContainer 'Radius.Compute/containers@2025-08-01-preview' = {
  name: 'result'
  properties: {
    environment: environment
    application: votingApp.id
    containers: {
      result: {
        image: resultImage
        ports: {
          web: {
            containerPort: 80
          }
        }
        env: {
          PORT: {
            value: '80'
          }
          POSTGRES_HOST: {
            value: postgresDb1.properties.host
          }
          POSTGRES_PORT: {
            value: '5432'
          }
          POSTGRES_USER: {
            value: postgresDb1.properties.username
          }
          POSTGRES_PASSWORD: {
            valueFrom: {
              secretKeyRef: {
                secretName: postgresSecret.name
                key: 'password'
              }
            }
          }
          POSTGRES_DB: {
            value: postgresDb1.properties.database
          }
          POSTGRES_SSLMODE: {
            value: 'require'
          }
        }
      }
    }
    connections: {
      postgresdb: {
        disableDefaultEnvVars: true
        source: postgresDb1.id
      }
    }
    codeReference: 'https://github.com/nithyatsu/example-voting-app/blob/047c81d1f93c53cad6074db9ad525bf37a541178/result/server.js#L89'
  }
}
