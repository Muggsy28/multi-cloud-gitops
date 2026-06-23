# Multi-Cloud GitOps Platform (AWS EKS + GCP GKE)

A reproducible, Git-driven Kubernetes platform spanning **two clouds** from a
**single ArgoCD control plane**. Terraform provisions an EKS cluster on AWS and
a GKE cluster on GCP; ArgoCD then deploys identical workloads to both using the
app-of-apps pattern. Onboarding a new service is a Git commit — no manual
`kubectl apply`.

> Built as an independent study project while preparing for the GCP
> Professional Cloud Architect certification.

## Why this exists

"Multi-cloud" is easy to claim and hard to demonstrate. This repo makes it
concrete: one source of truth in Git, one control plane, and the *same*
manifests reconciled onto AWS and GCP. It exercises the core SRE/platform
toolchain end to end — Terraform, Kubernetes, ArgoCD, GitOps.

See [docs/architecture.md](docs/architecture.md) for the design and a diagram.

## Stack

| Layer            | Tooling                                          |
|------------------|--------------------------------------------------|
| IaC              | Terraform (official AWS + Google modules)        |
| AWS compute      | EKS, managed node group, VPC across 3 AZs, IRSA  |
| GCP compute      | GKE (VPC-native, regional), Workload Identity    |
| GitOps / CD      | ArgoCD, app-of-apps, automated self-heal + prune |
| Sample workload  | podinfo (Kustomize base)                         |

## Repository layout

```
terraform/
  aws-eks/      # VPC + EKS + managed node group
  gcp-gke/      # VPC + GKE + autoscaling node pool
argocd/
  bootstrap/    # ArgoCD install + root app-of-apps
  apps/         # one Application per workload/target cluster
  base/         # shared, cloud-agnostic Kubernetes manifests
docs/
  architecture.md
```

## Prerequisites

- Terraform >= 1.5, kubectl, the ArgoCD CLI
- An AWS account with credentials configured (`aws configure`)
- A GCP project with billing enabled and `gcloud auth application-default login`

## Quick start

```bash
# 1. Provision AWS EKS
make aws-init && make aws-apply
aws eks update-kubeconfig --region us-east-1 --name gitops-aws

# 2. Provision GCP GKE
make gcp-init && make gcp-apply GCP_PROJECT=your-project-id
gcloud container clusters get-credentials gitops-gcp --region us-central1 --project your-project-id

# 3. Install ArgoCD in the AWS cluster and register GKE as a target
#    (full steps in argocd/bootstrap/README.md)
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
argocd cluster add <gke-context-name>

# 4. Point the manifests at YOUR fork, then launch the app-of-apps
#    Replace CHANGE_ME in argocd/bootstrap/root-app.yaml and argocd/apps/*.yaml
kubectl apply -f argocd/bootstrap/root-app.yaml
```

ArgoCD now reconciles `podinfo` onto both clusters and keeps them in sync with
Git. Try editing the replica count in `argocd/base/podinfo/deployment.yaml`,
commit, and watch both clusters converge.

## Teardown

```bash
make destroy GCP_PROJECT=your-project-id
```

## Notes & honest caveats

- This deploys real, billable infrastructure. The clusters are sized small, but
  remember to `make destroy` when finished.
- `CHANGE_ME` placeholders must be replaced with your GitHub repo URL and the
  GKE API endpoint (shown by `argocd cluster list`).
- Remote Terraform state (S3/GCS backends) is included but commented out —
  enable it before using this with a team.

## License

MIT
