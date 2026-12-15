# --- Proxmox Host & Datastore Discovery (Read-Only) ---

data "proxmox_virtual_environment_nodes" "all" {}

data "proxmox_datastores" "proxmox" {
  node_name = "proxmox"
}

data "proxmox_datastores" "pvedge" {
  provider  = proxmox.pvedge
  node_name = "pvedge"
}

data "proxmox_virtual_environment_dns" "proxmox" {
  node_name = "proxmox"
}

data "proxmox_virtual_environment_dns" "pvedge" {
  provider  = proxmox.pvedge
  node_name = "pvedge"
}

data "proxmox_virtual_environment_hosts" "proxmox" {
  node_name = "proxmox"
}

data "proxmox_virtual_environment_hosts" "pvedge" {
  provider  = proxmox.pvedge
  node_name = "pvedge"
}

output "host_datastores" {
  description = "Discovered storage pools and datastores across nodes"
  value = {
    proxmox = { for ds in data.proxmox_datastores.proxmox.datastores : ds.id => {
      type           = ds.type
      space_total_gb = format("%.1f GB", ds.space_total / 1073741824)
      space_free_gb  = format("%.1f GB", ds.space_available / 1073741824)
      active         = ds.active
      content_types  = ds.content_types
    } }
    pvedge = { for ds in data.proxmox_datastores.pvedge.datastores : ds.id => {
      type           = ds.type
      space_total_gb = format("%.1f GB", ds.space_total / 1073741824)
      space_free_gb  = format("%.1f GB", ds.space_available / 1073741824)
      active         = ds.active
      content_types  = ds.content_types
    } }
  }
}

output "host_dns_and_routing" {
  description = "Host DNS and /etc/hosts mapping"
  value = {
    proxmox = {
      dns_domain  = data.proxmox_virtual_environment_dns.proxmox.domain
      dns_servers = data.proxmox_virtual_environment_dns.proxmox.servers
      hosts       = data.proxmox_virtual_environment_hosts.proxmox.entries
    }
    pvedge = {
      dns_domain  = data.proxmox_virtual_environment_dns.pvedge.domain
      dns_servers = data.proxmox_virtual_environment_dns.pvedge.servers
      hosts       = data.proxmox_virtual_environment_hosts.pvedge.entries
    }
  }
}
