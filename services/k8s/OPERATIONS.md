# Cluster operations

Flux follows `main` from the public repository over read-only HTTPS. Do not commit credentials, kubeconfig, application data, or rendered Kubernetes Secrets. Existing application Secrets are supplied out of band.

## Initial adoption

The root reconciles existing app and network manifests with `prune: false`. Review a server-side dry-run and diff against the live cluster before handing over ownership. Leave Cilium and Longhorn with their existing Helm releases until their exact release names, values, and storage impact have been reviewed for adoption. The optional Synology provisioner and placeholder External Secrets configuration are not included. Media still uses its existing static Jellyfin NFS PV.

Install the pinned Flux controllers and apply the root sync only after the reviewed revision is on `main`. Verify the GitRepository revision, Kustomization readiness, workload replicas, and persistent-volume claims. Do not enable pruning until Flux ownership has been audited and stateful resources have recovery plans.
