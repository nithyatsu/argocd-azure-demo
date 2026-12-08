# Azure voting app with Radius and Argo CD

Definition-only GitOps companion to
[`nithyatsu/argocd-demo`](https://github.com/nithyatsu/argocd-demo).
There is no application source or image-build pipeline in this repository.

- `env/env.bicep`: published recipe registrations and the Azure Radius Environment.
- `app/app.bicep`: voting application, Redis sidecar, and Azure PostgreSQL database.
- `app/app.bicepparam`: immutable published image references and a password reference.
- `bicepconfig.json`: shared Radius Bicep extension configuration.
- `bootstrap.yaml`: namespace-scoped Secret-reference RBAC and an Argo CD
  ApplicationSet that syncs the environment before the application.

The vote frontend, worker, and Redis share one pod, as in the original demo.
The results frontend runs separately. Votes are persisted in Azure Database for
PostgreSQL; the Redis queue is ephemeral.

## Status

AKS, Radius edge, and Argo CD 3.6.4 are installed. Application deployment and
end-to-end acceptance checks are still in progress.

## Deployment

Use Kubernetes context `argocd-radius-demo`. Radius resource group `voting-azure`
and its Azure credentials must already exist. The Environment limits Azure
deployment to subscription `250f3bc8-9cd5-4fd8-acef-c29668099bd3`, resource group
`rg-argocd-radius-demo-app`; Radius uses the registered static service principal.
No Radius workload identity or GitHub Actions cloud login is needed.

Create `voting-deployment-inputs` in namespace `voting-azure` outside Git, with a
`postgresPassword` key containing a strong PostgreSQL administrator password.
Preserve this Secret on subsequent deployments; do not generate a new password
on each sync. `app.bicepparam` references the key with `radius.secretKeyRef`.
Argo CD renders only the reference; the Radius controller reads the Secret using
the narrowly scoped `radius-deployer` service account.

Apply the bootstrap after the input Secret is ready:

```bash
kubectl --context argocd-radius-demo apply -f bootstrap.yaml
kubectl --context argocd-radius-demo -n argocd get applications
```

Progressive ApplicationSet syncs must be enabled in Argo CD. The
`voting-azure-environment` Application must become Healthy before
`voting-azure-application` syncs. Automatic pruning is not enabled.

The web Services are private. Once deployed, run these in separate terminals:

```bash
kubectl --context argocd-radius-demo -n voting-azure port-forward service/vote-vote 8080:80
kubectl --context argocd-radius-demo -n voting-azure port-forward service/result-result 8081:80
```

Vote at <http://localhost:8080> and view results at <http://localhost:8081>.

## Published artifacts

The three existing public `ghcr.io/nithyatsu/example-voting-app-*` images are
digest-pinned AMD64 builds of source revision
[`047c81d1f93c53cad6074db9ad525bf37a541178`](https://github.com/nithyatsu/example-voting-app/tree/047c81d1f93c53cad6074db9ad525bf37a541178).
No images are built or published by this repository.

The Environment registers published Kubernetes container/Secret recipes and
Azure Verified Module `db-for-postgre-sql/flexible-server:0.15.2`. PostgreSQL
parameter/output bindings follow the
[published Azure-AKS pack at `0c3eaf14e7acc074420e78fda4d66c51541a8145`](https://github.com/radius-project/resource-types-contrib/blob/0c3eaf14e7acc074420e78fda4d66c51541a8145/recipe-packs/azure-aks/azure-aks.bicep),
with its default empty server-configuration overrides. Kubernetes recipe tags
are pinned to that reviewed release. No custom recipe implementation is authored
or published.

## Demo security limits

The operator approved the stock PostgreSQL recipe's public endpoint and all-IP
firewall rule for this disposable demo. Database authentication and TLS are
required, but the reused prototype application images do not verify server
certificates. This is not a production security configuration.

Secret parameter references require the installed edge CRD/controller/plugin;
the feature is preview functionality, not a hard multi-tenancy boundary.
Never commit Azure client secrets, database passwords, generated Secret
manifests, or kubeconfig files.
