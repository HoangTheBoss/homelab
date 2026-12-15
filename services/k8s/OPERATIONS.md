# Cluster operations

Flux follows `main` from the public repository over read-only HTTPS. Do not commit credentials, kubeconfig, application data, or rendered Kubernetes Secrets. Existing application Secrets are supplied out of band.

## Initial adoption

The root reconciles existing app and network manifests with `prune: false`. Review a server-side dry-run and diff against the live cluster before handing over ownership. Leave Cilium and Longhorn with their existing Helm releases until their exact release names, values, and storage impact have been reviewed for adoption. The optional Synology provisioner and placeholder External Secrets configuration are not included. Media still uses its existing static Jellyfin NFS PV.

Install the pinned Flux controllers and apply the root sync only after the reviewed revision is on `main`. Verify the GitRepository revision, Kustomization readiness, workload replicas, and persistent-volume claims. Do not enable pruning until Flux ownership has been audited and stateful resources have recovery plans.

## Internal admin UIs

- `k3s.nguyenhoang.cloud`: Headlamp with its pinned Flux plugin. See the [Authentik OIDC setup](apps/admin-ui/OIDC.md); the temporary `headlamp/headlamp-viewer` token remains a read-only fallback that cannot read Secrets, exec, or change resources. Headlamp's pod has no cluster-admin binding.
- `longhorn.k3s.nguyenhoang.cloud`: Longhorn UI, temporary login `longhorn-viewer` (the UI still has administrative capabilities). `hubble.k3s.nguyenhoang.cloud`: Cilium flow UI, temporary login `hubble-viewer`. Neither has its own user authentication; Caddy enforces separate Basic Auth logins on top of its LAN restriction. The bcrypt verifier files are local to Caddy (`/etc/caddy/portal-auth/*.users`, `root:caddy`, mode `0640`). Validate and reload Caddy after rotating them; remove their imports before deleting the files. The dedicated admin Gateway (`10.17.3.12`) only accepts edge Caddy (`10.17.1.10`), with no NodePort. The Caddy fragment relies on the live edge's existing `local_matcher` and globally configured DNS-01 issuer; validate against the live base configuration before reloading. Do not publish these through a tunnel or port-forward the Gateway. The Longhorn and Hubble routes require the corresponding UI Services to be installed first.
- K3s metrics-server provides current CPU/RAM via `kubectl top` and the Headlamp views. Hubble covers flows, not time-series monitoring. Start with this; if historical metrics are needed, use a short-retention Prometheus with a bounded PVC and no public endpoint.
- Point internal DNS for the three UI names at edge Caddy (`10.17.1.10`), not the cluster gateway. `platform/monitoring/` is an opt-in Prometheus release (3 days / 2 GiB PVC, without alertmanager or exporters) and is not reconciled by default.

## Infisical preparation

Keep existing Secrets out of band until a scoped Infisical project/environment and machine identity are available. `platform/secrets/` prepares a pinned External Secrets Operator release but is not reconciled by default. Create a namespace-scoped Infisical `SecretStore` with its authentication Secret supplied out of band, and test a disposable key first. Confirm the generated Secret is correct before adopting any existing application Secret; use a retention policy and a rollback copy during migration. Do not give the machine identity access to unrelated projects or environments.
