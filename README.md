# HoangTheBoss' Homelab

This repository contains the Infrastructure as Code (IaC), host and cluster automation, GitOps platform definitions, and service configurations for my homelab across two standalone Proxmox VE nodes.

---

## Architecture Overview

```text
homelab/
├── .github/workflows/        # [CI/CD] Automated pull request & push validation (OpenTofu + Kustomize)
│   └── ci.yml
│
├── infra/                    # [Purpose: Infra] Hypervisors, VMs & Containers (OpenTofu)
│   ├── backend.tf            # Cloudflare R2 remote state (single state file)
│   ├── providers.tf          # bpg/proxmox (proxmox @ 10.17.0.30 & pvedge @ 10.17.0.28)
│   ├── locals.tf             # Unified locals for ALL VMs & LXCs across both hosts
│   ├── main.tf               # Root module invoking proxmox_vm & proxmox_lxc
│   ├── cloud-init/           # Cloud-Init snippets (Ubuntu Server 24.04 LTS)
│   └── modules/              # Reusable modules (proxmox_vm, proxmox_lxc)
│
├── automation/               # [Purpose: Automation] Host & Cluster Orchestration
│   ├── Makefile              # Quick CLI runner for Ansible targets
│   ├── ansible.cfg
│   ├── inventory/hosts.ini   # Homelab inventory (k3s-01, k3s-02, k3s-03, proxmox, pvedge)
│   ├── inventory/group_vars/all.yml # API VIP, version pins, CIDRs, disable args
│   ├── site.yml              # Master cluster genesis playbook
│   └── playbooks/
│       ├── bootstrap/        # 01-prep -> 02-kube-vip -> 03-k3s -> 04-cilium -> 05-flux -> 06-kubeconfig
│       └── maintenance/      # Non-K8s operations (LXC updates, backup checks)
│
└── services/                 # [Purpose: Services] All Workloads & Routing (Inside & Outside K8s)
    ├── edge/                 # [Outside K8s] Reverse proxies & DNS
    │   ├── caddy/Caddyfile   # Edge TLS reverse proxy (LXC 101 on pvedge)
    │   └── adguard/          # Local DNS resolver (LXC 102 on pvedge)
    │
    ├── standalone/           # [Outside K8s] Standalone VM/LXC services
    │   ├── synology/         # Synology NAS NFS exports & backup paths (VM 100 on proxmox)
    │   └── jellyfin/         # GPU-accelerated media server (LXC 109 on proxmox)
    │
    └── k8s/                  # [Inside K8s] Pure GitOps Root (Watched by Flux CD)
        ├── kustomization.yaml
        ├── flux-system/      # Root GitRepository & Kustomization syncing this repo
        ├── platform/         # Core platform services (networking, storage, secrets)
        │   ├── networking/   # Cilium L2 LB Pool, Announcement Policy & Gateway API Gateway
        │   ├── storage/      # Longhorn (2x replica) & Synology NFS provisioners (HelmReleases)
        │   └── secrets/      # External Secrets Operator (ESO) & ClusterSecretStore
        └── apps/             # In-cluster workloads & Gateway API HTTPRoutes
            └── routing/      # Gateway API HTTPRoutes (Longhorn, Hubble, Grafana)
```

---

## Servers & Hardware

### 1. Main Node (`proxmox` @ `10.17.0.30`)
- **CPU**: Intel Xeon E5-2650 v4 @ 2.20GHz (12C24T)
- **RAM**: 64GB DDR4 ECC (4 x 16GB RDIMM)
- **GPU**: NVIDIA GeForce GTX 1650 4GB (passthrough to Jellyfin LXC 109)
- **Storage**:
  - `HDD1`: WD Blue 1TB SATA3 (Boot + ISO + VMs)
  - `SSD1`: Kingston A400 120GB SATA3 SSD
  - `JMicron JMB585 HBA`: WD Purple 2TB + 2x Seagate Constellation 4TB (passthrough to Synology NAS VM 100)
- **Workloads**: Synology NAS (VM 100), K3s server nodes (VMs 301–303), Media & Sync LXCs. The former Docker host (VM 202) was retired after migration.

### 2. Edge Node (`pvedge` @ `10.17.0.28`)
- **CPU**: AMD Ryzen 7 5825U @ 4.5 GHz (8C16T)
- **RAM**: 12GB DDR4
- **Storage**: Intel 660p 512GB NVMe SSD (`local-btrfs`)
- **Workloads**:
  - `openwrt-geofront` (VM 100): Router with physical PCIe passthrough for WAN/LAN & WireGuard VPN edge.
  - `caddy` (LXC 101): Internet edge TLS reverse proxy.
  - `adguard` (LXC 102): Local DNS resolver (`10.17.0.53`).

> [!CAUTION]
> **Safety Guard**: `openwrt-geofront` (VM 100 on `pvedge`) terminates the remote VPN connection. Never apply automated in-place updates or restarts remotely to this VM.

---

## Kubernetes Cluster Architecture

| Component | Specification |
| :--- | :--- |
| **Nodes** | 3x Ubuntu Server 24.04 LTS (VMs 301, 302, 303), 4 vCPU, 8GB RAM, 70GB disk on `local-zfs` |
| **Topology** | Symmetrical Control-Plane / Worker Nodes with embedded etcd HA |
| **API HA VIP** | `10.17.2.10:6443` managed via **kube-vip** static pods (ARP broadcast mode) |
| **Subnets** | Pod CIDR: `10.42.0.0/16` \| Service CIDR: `10.43.0.0/16` |
| **CNI** | **Cilium eBPF** (Native routing, `autoDirectNodeRoutes`, `kubeProxyReplacement`, zero iptables) |
| **GitOps Engine** | **Flux CD** (reconciles `./services/k8s` directly from Git) |
| **Secrets Engine** | **External Secrets Operator (ESO)** (syncs secrets at runtime from 1Password/Vault/Cloudflare) |
| **Ingress** | **Gateway API** (`Gateway` + `HTTPRoute`) via Cilium internal Envoy listeners |
| **LoadBalancer** | **Cilium L2 Announcements** with IP pool `10.17.3.10 - 10.17.3.30` (Gateway VIP: `10.17.3.10`) |
| **Storage (In-Cluster)** | **Longhorn** for migrated Docker local-mount app state (`longhorn` StorageClass, 2x replication; RWO for single-writer state, RWX via `share-manager` for shared files) |
| **Storage (Bulk RWX)** | **Synology NFS** (`10.17.1.100`): static RWX PV/PVC with `Retain` for `/volume1/Jellyfin`; optional `synology-nfs` dynamic provisioner for `/volume1/k3s-shared` |
| **Edge Routing** | External Caddy reverse-proxies `*.example.com` to Cilium Gateway API VIP `10.17.3.10:80` |

---

## Reconcile Current Infrastructure Before Cluster Bootstrap

The same remote state covers `proxmox` and `pvedge`. From a machine that can reach both Proxmox APIs on port 8006, use an operator shell already configured for the R2 backend and Proxmox providers. Do not copy credentials or state into the repository or into a PR.

```bash
cd infra
tofu init -lockfile=readonly
tofu plan -refresh-only
tofu plan
```

Run these as review steps only. The refresh-only plan shows changes to existing tracked objects; the normal plan evaluates desired changes, including any new K3s VMs. Check unmanaged guests against Proxmox inventory separately before adding or importing them. Resolve unexpected drift or replacements before provisioning. In particular, stop if the plan touches `openwrt-geofront` (VM 100 on `pvedge`); do not update or restart the remote VPN router remotely.

`imports.tf` stages adoption of existing primary-host LXCs 107, 110, and 111. Review adoption separately from K3s provisioning: do not apply a mixed plan or any plan that proposes creating, updating, replacing, or deleting a live guest. Preserve the existing `pvedge` LXC 102 state address for AdGuard; LXC 103 is absent in Proxmox and should not be moved onto 102. The router currently returns unset agent type and keyboard layout; provider defaults still produce a router update in the full plan. Do not apply that plan.

## Deployment Runbook (After Drift Review and Approval)

### Step 1: OpenTofu VM Provisioning

The K3s VMs reference the OpenTofu-managed cloud image and cloud-init snippet. For a fresh deployment, verify `local` on `proxmox` supports `iso` and `snippets`. For the pilot, review an isolated plan targeting `'module.proxmox_vm["301"]'`; it should include those two prerequisites and no other guests. AWS/Proxmox credentials configured for planning do not imply approval to apply.

For each stage, save the plan outside the checkout in a private directory, review it, and apply only that exact plan after approval. Do not publish the plan file; it can contain sensitive values. If unrelated workloads appear in a targeted plan, stop and inspect the dependency graph rather than applying it.

### Step 2: Bootstrap Cluster Genesis via Ansible
```bash
cd ../automation  # From infra/
ansible-galaxy collection install -r requirements.yml && ansible-playbook --syntax-check site.yml
```

Use Ansible Core 2.19.x for CI parity. Verify SSH access to all three VMs and supply the server token from a secure operator environment for new joins. For a fresh cluster, restore app Secrets and provision Longhorn and Synology export access before adopting workloads; the running cluster already relies on those dependencies.

Once the target cluster and Flux revision are approved, `make all` in `automation/` runs the live `site.yml` sequence. It ends by writing cluster access credentials to the ignored `automation/kubeconfig.yaml`.

The bootstrap versions are pinned in `automation/inventory/group_vars/all.yml`. When changing them, render the Cilium chart for both the pilot and HA settings; Ansible syntax validation does not verify Helm chart compatibility.

### Step 3: GitOps

Flux follows `main` and reconciles `./services/k8s` with pruning disabled during adoption. See [cluster operations](services/k8s/OPERATIONS.md) for what Flux owns, including the intentionally separate Cilium and Longhorn Helm releases.
