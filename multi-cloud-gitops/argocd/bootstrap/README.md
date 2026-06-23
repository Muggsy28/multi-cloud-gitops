# Bootstrapping ArgoCD

ArgoCD runs in one cluster (the "hub") and deploys to both the AWS and GCP
clusters as registered targets. This keeps a single GitOps control plane.

## 1. Install ArgoCD into the hub cluster

```bash
# Point kubectl at the cluster you want to host ArgoCD (e.g. the EKS one).
kubectl create namespace argocd
kubectl apply -n argocd \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for it to come up.
kubectl -n argocd rollout status deploy/argocd-server
```

## 2. Log in to the ArgoCD CLI

```bash
# Initial admin password:
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d; echo

kubectl -n argocd port-forward svc/argocd-server 8080:443 &
argocd login localhost:8080 --username admin --insecure
```

## 3. Register the second cluster as a deploy target

```bash
# Context for the GKE cluster must exist in your kubeconfig.
argocd cluster add <gke-context-name>
```

The registered cluster's API server URL is what you reference in the
`destination.server` field of the GCP-targeted Application.

## 4. Apply the root app-of-apps

Edit `root-app.yaml` and replace `CHANGE_ME` with your GitHub org/user, then:

```bash
kubectl apply -f argocd/bootstrap/root-app.yaml
```

From here, everything is Git-driven. ArgoCD continuously reconciles the
cluster state to match `argocd/apps/`.
