# AdGuard Home (Edge DNS Resolver)

- **Host**: `pvedge` (`10.17.0.28`)
- **Container**: LXC `102` (`adguard`)
- **IP Address**: `10.17.0.53/22` (VLAN 17 on `vmbr0`)
- **Upstream DNS**: Cloudflare (`1.1.1.1`, `1.0.0.1`) / Quad9 (`9.9.9.9`)
- **Local DNS Rewrites**:
  - `*.example.com` -> `10.17.1.10` (Edge Caddy LXC on `pvedge`) or `10.17.3.10` (Cilium Gateway API VIP)
