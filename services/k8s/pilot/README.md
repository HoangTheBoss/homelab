# Docker migration queue

These pilots are outside Flux's resource tree. They must not create Caddy routes, DNS records, LoadBalancer services or production writers during rehearsal. Keep the Docker side available until each restore and rollback procedure is verified.

## Actual Budget — next shadow

`actual-budget/` pins the running Docker image and uses one node-local PVC for `/data` (about 6 MiB on the source at inventory time). Apply `isolation.yaml` first and verify the deny-all policy in `actual-budget-pilot` before applying `workload.yaml`. Don't use a single Kustomize apply for this staged rollout. Test the empty shadow through a localhost port-forward and verify Cilium enforces ingress and egress isolation before restoring any real data.

Use an application-consistent export/backup or stop just `actual_server-actual_server-1` for a cold copy of `/root/actual-data`. Keep the archive private. Scale the shadow to zero and wait for its pod to terminate, then replace (don't merge) the shadow's seeded PVC contents, preserving source ownership and permissions. Verify login and a representative budget on localhost before switching to the final HTTPS URL.

Freeze source writes before taking the final backup and switching traffic. If the K3s instance has accepted writes and a rollback is needed, freeze it first, back up its current data, and reconcile those writes before re-enabling Docker. Don't switch back to a stale copy or accept writes on both sides.

## Media — validate VPN, storage and memory before moving

`main:MediaStack/docker-compose.yml` confirms the shared namespace but omits running helpers such as cross-seed and cleanuparr. Use the live Docker inventory, not that file alone, for the migration.

1. Keep Gluetun, qBittorrent, and Prowlarr on Docker until the candidate Kubernetes pod can enforce the VPN kill switch. Keep the three in a single Pod for their shared network namespace. Only Gluetun should receive `NET_ADMIN` and `/dev/net/tun`; inject VPN credentials out of band. Verify tunnel health, DNS, and that application egress is blocked when the tunnel is disconnected **before** restoring operational configs. Never expose their Web UIs on the LAN as part of rehearsal.
2. The live media mount is `10.17.1.100:/volume1/Jellyfin`, presented as `/data` inside containers that need it. Verify export access from VM 301, matching identities and permissions, and hardlinks/atomic moves on the intended mount. Use a sacrificial path for write tests, not the live library. This export is not the unverified `/volume1/k3s-shared` export.
3. Measure peak memory before duplicating the download tier. qBittorrent alone previously measured 2.73 GiB, so it does not fit comfortably beside the 4 GiB pilot's platform and other workloads at that observed usage. After capacity and VPN checks pass, move Gluetun → qBittorrent/Prowlarr → cross-seed, preserving torrent resume data. Restore Sonarr, Radarr, and cleanuparr with automation disabled until paths and download-client endpoints are verified. Doplarr and Profilarr come after their upstreams. Keep Seerr stopped.

Use one statically bound NFS PV/PVC with `ReadWriteMany` and `Retain` for the existing Jellyfin export. The built-in `nfs` volume is enough on the pilot (VM 301 already has `mount.nfs`). If the cluster later adopts `nfs.csi.k8s.io`, use a static CSI PV for that same export rather than a dynamically created subdirectory. Mount the same share at `/data` for movers and importers so torrent data and libraries stay on one filesystem; verify hardlinks with a test file before moving an importer. Keep `/config`, SQLite files, and other app state on separate PVCs. VM 301 can reach NAS TCP/2049; actual mount authorization and write behavior are not yet verified.

## Storage & Mount Rules for 3-Node Floating

Pilot workloads on single-node `k3s-01` use `local-path` PVCs for rehearsal only, until the three-node Longhorn cluster is up. Before allowing pods to float across all three nodes:

1. **Docker local mounts → Longhorn:** Move each host bind mount or Docker named volume to a fresh PVC with `storageClassName: longhorn`. The LubeLogger and Authentik structured databases move to CT 900 PostgreSQL 18 instead, and `/var/run/docker.sock` is never mounted in Kubernetes. Doplarr's token-bearing config can be injected as an out-of-band Secret instead of stored on a PVC. `PersistentVolumeClaim.spec.storageClassName` is immutable; migrate data into fresh claims before cutover. No `local-path` or `hostPath` in production.
2. **Use RWO for single-writer state:** Keep SQLite and LiteDB off NFS, including Longhorn RWX, to avoid file-locking and corruption risks. Use Longhorn `ReadWriteOnce` PVCs with `strategy.type: Recreate` to avoid overlapping writers and cross-node Multi-Attach errors. Use Longhorn `ReadWriteMany` for files that must be shared by pods on different nodes. All K3s nodes have `open-iscsi` and `nfs-common` for Longhorn block volumes, Longhorn RWX via the built-in NFSv4.1 `share-manager`, and static Synology NFS mounts.
3. **Existing Docker NFS mounts → same Synology share:** Keep `/mnt/jellyfin` (`10.17.1.100:/volume1/Jellyfin`, NFSv4.1) on Synology. Use one statically bound NFS PV/PVC with `ReadWriteMany` and reclaim policy `Retain`, mounted at `/data` by the same consumers in the `media` namespace. Do not use node `/etc/fstab` mounts with `hostPath` or the optional `synology-nfs` dynamic StorageClass for this share.
4. **Authorize all three K3s node IPs on external dependencies:** Cilium's native routing with `bpf.masquerade: true` (`ipv4NativeRoutingCIDR: 10.42.0.0/16`) makes pod egress to LAN services such as PostgreSQL appear from the hosting node IP. CT 900 `pg_hba.conf` already allows `10.17.2.11`, `10.17.2.12`, and `10.17.2.13`; Synology DSM still needs to authorize those IPs for NFS mounts on all three nodes.
5. **Keep Deployments node-agnostic:** Do not set `nodeSelector` or `nodeName` on application Deployments.

### Per-app floating storage matrix

| Workload | Structured DB | App state / files | Bulk media mount | Deployment strategy |
|---|---|---|---|---|
| **LubeLogger** | CT 900 PostgreSQL 18 (`lubelogger`) | Separate `longhorn` (RWO) PVCs for `/App/data` (~396 KiB on source; no live LiteDB in production) and `/root/.aspnet/DataProtection-Keys` (~20 KiB) | None | `Recreate` |
| **Actual Budget** | Embedded SQLite (`/data`) | `longhorn` (RWO) for `/data` (~5.8 MiB) | None | `Recreate` |
| **Media stack** (`media` namespace) | Embedded SQLite under `/config` where used | Separate `longhorn` (RWO) PVCs per local mount; see inventory below | Shared static RWX `Retain` NFS PV/PVC (`10.17.1.100:/volume1/Jellyfin` → `/data`) for qBittorrent, Sonarr, Radarr, cleanuparr, and cross-seed | `Recreate` for workloads with RWO PVCs |
| **Authentik** | CT 900 PostgreSQL 18; no Redis | Separate `longhorn` (RWX) PVCs for `/media` (~88 KiB) and `/templates` (~4 KiB), shared by server and worker so they can float independently. Worker-only `/certs` (~4 KiB) uses `longhorn` (RWO); use RWX if shared. No Docker socket. | None | `Recreate` for the worker with RWO `/certs` |

Media stack local mount inventory (one RWO PVC per mount, except Doplarr if using a Secret):

| Container | Mount path | Source size |
|---|---|---:|
| `gluetun` | `/gluetun` | 8.4 MiB |
| `qbittorrent` | `/config` (including resume data) | 49.6 MiB |
| `prowlarr` | `/config` | 154.1 MiB |
| `sonarr` | `/config` | 299.1 MiB |
| `radarr` | `/config` | 346.6 MiB |
| `cleanuparr` | `/config` | 6.6 MiB |
| `cross-seed` | `/config` | 79.4 MiB |
| `profilarr` | `/config` | 216.7 MiB |
| `doplarr` | `/config.toml` (read-only; out-of-band Secret or `longhorn` RWO PVC) | 8 KiB |

Never commit Doplarr's API tokens to Git. The active local mounts totaled ~1.17 GiB on `alpine-testing` on 2026-12-15, which fits easily on 70 GiB node disks with two Longhorn replicas. This estimate excludes the Synology media library and PostgreSQL data.

### Transition path from 1-node pilot to 3-node floating

1. In Synology DSM (`10.17.1.100`), authorize `10.17.2.11`–`10.17.2.13` on `/volume1/Jellyfin`, the only export required by the migrated workloads. Verify mounts and hardlinks on a sacrificial path. **Capacity warning:** On 2026-12-15, `/volume1/Jellyfin` reported only ~6.9 GiB free out of 5.2 TB (100% used). Free space or expand capacity before enabling production media writes.
2. Before enabling Flux, either export `/volume1/k3s-shared` to all three nodes or remove/disable `platform/storage/synology-nfs/` from Flux reconciliation. The optional dynamic provisioner requires that export while enabled, even though migrated workloads do not need it. `/volume1/k3s-backups` is optional for the Longhorn backup target and off-host CT 900 PostgreSQL backups; check NAS capacity first.
3. Expand the cluster to 3 nodes (`k3s-01..03`) and enable Flux/Longhorn (`createDefaultDiskLabeledNodes: false` creates default disks on all symmetrical nodes) before promoting workloads to production.
4. Keep `local-path` pilot PVCs strictly isolated to single-node rehearsal. Provision fresh `longhorn` PVCs in production namespaces, restore verified backups, and bind the static Jellyfin NFS claim for media consumers before switching edge Caddy/`HTTPRoute` traffic.

## Central PostgreSQL and Valkey

Proxmox CT 900 (`postgresql`, `10.17.1.90`, Debian 13, PostgreSQL 18.4) is running and prepared for rehearsal; CT 901 (`valkey`, `10.17.1.91`) remains stopped with no confirmed client. Do not start CT 901 without reviewing the host memory budget.

- **Verified CT 900 baseline:** Empty prior to rehearsal (`postgres`, `template0`, `template1` only). `pg_hba.conf` is hardened to `peer` (local `postgres`), `scram-sha-256` (localhost), and `hostssl` + `scram-sha-256` restricted to `10.17.2.11/32`, `10.17.2.12/32`, and `10.17.2.13/32` (non-K3s LAN hosts rejected). `conf.d/99-homelab.conf` sets `password_encryption = 'scram-sha-256'`, `max_connections = 200` (headroom for Authentik 2025.10+ connection usage), and `shared_buffers = '256MB'`.
- **Automated local backups & open prerequisites:** `pg-logical-backup.timer` runs daily at 03:30 (`pg_dumpall --globals-only` + `pg_dump -Fc` to `/var/backups/postgresql`, 14-day retention, `0700`/`0600`). Off-host backup shipping (e.g., to `/volume1/k3s-backups` or PBS) and reconciling CT 900's `started` / `on_boot` state in `infra/locals.tf` are still pending before production cutover.
- **LubeLogger rehearsal:** Verified `lubelogger-pilot` connecting over TLSv1.3 (`10.17.2.11`) to CT 900 database `lubelogger_pilot`, initializing the `app` schema tables (`apikeyrecords`, `tokenrecords`, `userconfigrecords`, `userrecords`), and verified `pg_restore --list` on `lubelogger_pilot.dump`. Next step is importing `cartracker.db` via `/migration` and verifying records.
- **Per-app DB placement:** Keep Actual Budget on its `/data` PVC. Move existing Sonarr, Radarr, and Prowlarr instances with SQLite on separate `longhorn` `/config` PVCs ([Servarr migration guide](https://wiki.servarr.com/sonarr/postgres-setup) marks SQLite conversion unsupported). Authentik 2025.12.x supports PostgreSQL 14–18; rehearse a logical restore on CT 900 separately from its K3s cutover. Keep credentials out of Git and never expose port 5432 publicly. Keep K3s on embedded etcd.

## Authentik — migrate last

The live Authentik 2025.12.6 Compose stack still starts Redis, but [Authentik removed its Redis dependency in 2025.10](https://docs.goauthentik.io/releases/2025.10/#redis-removal). Leave the source Compose stack unchanged during rehearsal; the replacement uses CT 900 PostgreSQL 18, not Redis or Valkey. Rehearse an isolated logical PostgreSQL restore and preserve the application media/templates/certs and original secret key. Bring up PostgreSQL, then server/worker, then the LDAP outpost; verify TLS, browser login and an LDAP bind before changing production endpoints. Don't mount Docker's socket into Kubernetes; decide the Kubernetes outpost integration and preserve rollback to the existing Docker deployment before cutover.

Leave Portainer on Docker while it still manages the source containers. The stopped CouchDB is not part of this migration queue.
