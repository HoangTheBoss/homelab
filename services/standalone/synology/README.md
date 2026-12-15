# Synology NAS (Bulk Storage & Backups)

- **Host**: `proxmox` (`10.17.0.30`)
- **VM**: VM `100` (`xpenology-nas`, `10.17.1.100`)
- **Hardware**: JMicron JMB585 HBA PCIe Passthrough (`0000:02:00.0`)
- **Storage Volumes**:
  - `HDD2`: WD Purple 2TB SATA
  - `HDD3+4`: Seagate Constellation ES.3 4TB SATA
- **NFS Exports (`10.17.1.100`)**:
  - Live `showmount -e 10.17.1.100` currently exposes only `/volume1/Jellyfin` to `192.168.2.161`, `10.17.0.39` (`alpine-testing`), and `10.17.0.30` (`proxmox`). None of the K3s nodes (`10.17.2.11`–`10.17.2.13`) are authorized yet, and `/volume1/k3s-shared` and `/volume1/k3s-backups` are not yet exported.
  - `/volume1/Jellyfin` — **Required for migrated media workloads.** Keep the existing Docker NFS share via one static `ReadWriteMany` NFS PV/PVC with reclaim policy `Retain`, mounted at `/data` in the `media` namespace. In DSM, authorize `10.17.2.11`–`10.17.2.13` (Read/Write, NFSv4.1, non-privileged ports allowed). Keep the existing clients and align Squash/UID mapping with media ownership `1024`/`1026` or test explicitly before cutover. **Capacity warning:** On 2026-12-15, the share reported only ~6.9 GiB free out of 5.2 TB (100% used). Free space or expand capacity before enabling production media writes.
  - `/volume1/k3s-backups` — **Recommended, not required for migration.** Check free space on `/volume1` before choosing this export as a Longhorn backup target or as a destination for off-host CT 900 PostgreSQL backups. If used, grant Read/Write NFSv4.1 access to the backup clients (`10.17.2.11`–`10.17.2.13` for Longhorn, or CT 900 at `10.17.1.90` if it writes directly).
  - `/volume1/k3s-shared` — **Optional.** Migrated Docker services use Longhorn for local mounts and keep existing NFS mounts on `/volume1/Jellyfin`. Export `/volume1/k3s-shared` to `10.17.2.11`–`10.17.2.13` only if Flux continues to reconcile `services/k8s/platform/storage/synology-nfs/` (`nfs-subdir-external-provisioner`, StorageClass `synology-nfs`). While enabled, the provisioner requires this export (Read/Write, NFSv4.1, with Squash/UID mapping compatible with the provisioner and workloads). If not exporting it, remove or disable the provisioner from Flux reconciliation.
- **LDAP Client (Authentik Outpost):**
  - **Server:** `10.17.3.11` (Cilium L2 LoadBalancer for `authentik/ak-outpost-authentik-ldap-outpost`, port `389`)
  - **Bind DN:** `cn=ldapbind,ou=users,dc=ldap,dc=nguyenhoang,dc=cloud`
  - **General:** Encryption `None`, Base DN `dc=ldap,dc=nguyenhoang,dc=cloud`, Filters/Attributes `Custom` (`passwd.uid` → `cn`, all other mappings blank)
  - **Advanced:** Update user/group list `1440` minutes, Group member attribute `memberOf`, Expand nested groups enabled (`5` levels); CIFS plain text auth, UID/GID shifting, verify server cert, and client cert all disabled.
