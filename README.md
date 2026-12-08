# Azure voting app with Radius and Argo CD

This repository is being set up for an end-to-end GitOps demo on Azure Kubernetes
Service. Argo CD uses the published Radius Bicep plugin to reconcile application
definitions through Radius.

The voting app has three application images:

- `vote`: Flask frontend, which queues votes in Redis.
- `worker`: .NET worker, which persists queued votes in PostgreSQL.
- `result`: Node.js results frontend, which reads PostgreSQL.

The target profile uses Azure Database for PostgreSQL and Kubernetes-hosted Redis.
Radius uses static Azure service-principal credentials registered outside Git.
Only published Radius recipe packs and recipes are used; this repository does not
publish custom recipes.

## Status

AKS, Radius edge, and Argo CD 3.6.4 are installed. Application deployment is not
complete yet. Do not treat this repository as a validated end-to-end walkthrough
until the deployment and acceptance tests have completed.

The operator approved the published Azure PostgreSQL recipe's public endpoint and
all-IP firewall rule for this disposable demo. PostgreSQL authentication and TLS
are still required. This network configuration is not a production recommendation.

## Source

The application directories and license were imported from
[`nithyatsu/example-voting-app` at `a93126e98123abcfd6342d30eb0f5597d1bfafe3`](https://github.com/nithyatsu/example-voting-app/tree/a93126e98123abcfd6342d30eb0f5597d1bfafe3).
That repository is not modified by this demo.

The PostgreSQL clients verify server certificates when TLS is enabled. The
`result` image build requires an explicit `NPM_REGISTRY` build argument so the
operator can select a registry without committing a machine-specific mirror.

Application image builds will publish only under
`ghcr.io/nithyatsu/argocd-azure-demo/`. No application images are published into
the upstream Radius project's registry.

Never commit Azure client secrets, database passwords, registry tokens, generated
Secret manifests, or kubeconfig files.
