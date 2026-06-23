# Architecture

```
                          ┌─────────────────────────────┐
                          │        Git repository        │
                          │   (this repo, branch: main)  │
                          │                              │
                          │  terraform/   argocd/        │
                          └───────────────┬──────────────┘
                                          │ ArgoCD watches
                                          │ argocd/apps (app-of-apps)
                          ┌───────────────▼──────────────┐
                          │   ArgoCD control plane (hub)  │
                          │   running in the EKS cluster  │
                          └───────┬───────────────┬───────┘
                       reconciles │               │ reconciles
                                  ▼               ▼
                    ┌───────────────────┐   ┌───────────────────┐
                    │  AWS  — EKS        │   │  GCP — GKE         │
                    │  podinfo namespace │   │  podinfo namespace │
                    └───────────────────┘   └───────────────────┘
```

## Design decisions

**One control plane, two clouds.** ArgoCD runs in a single hub cluster and
treats the second cluster as a registered deploy target. This avoids running
duplicate GitOps tooling and gives a single pane of glass for sync status,
drift, and rollbacks across AWS and GCP.

**App-of-apps.** A single `root` Application points at `argocd/apps/`. Every
file there is itself an Application. Onboarding a new service is a Git commit,
never a `kubectl apply`. This is what makes the platform self-service.

**Identical base manifests.** Both clouds reconcile the *same* manifests under
`argocd/base/podinfo`. That proves the deployment is genuinely cloud-agnostic
rather than two parallel hand-maintained copies.

**Least privilege by default.** EKS uses IRSA and GKE uses Workload Identity,
so workloads assume scoped cloud identities through their service accounts
instead of relying on node-level credentials.

**Autoscaling everywhere.** Both node pools are configured with min/max bounds
so the platform can absorb traffic spikes — the same pattern used in
production e-commerce workloads.

## Cost note

Running two managed Kubernetes control planes plus NAT gateways is not free.
Tear everything down with `make destroy` when you are done experimenting.
Both clusters are intentionally sized small (2× t3.medium / e2-standard-2).
