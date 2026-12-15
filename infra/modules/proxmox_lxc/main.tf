resource "proxmox_virtual_environment_container" "this" {
  node_name     = var.node_name
  vm_id         = var.vm_id
  tags          = var.tags
  unprivileged  = var.unprivileged
  start_on_boot = var.start_on_boot
  started       = var.started
  description   = var.description
  protection    = var.protection

  initialization {
    hostname = var.name

    dynamic "dns" {
      for_each = var.dns != null ? [var.dns] : []
      content {
        domain  = lookup(dns.value, "domain", null)
        servers = lookup(dns.value, "servers", null)
      }
    }

    dynamic "ip_config" {
      for_each = var.network_interfaces
      content {
        ipv4 {
          address = ip_config.value.ipv4_address
          gateway = ip_config.value.ipv4_gateway
        }
      }
    }
  }

  dynamic "cpu" {
    for_each = var.cpu_cores == null ? [] : [var.cpu_cores]
    content {
      cores = cpu.value
    }
  }

  memory {
    dedicated = var.memory_dedicated
    swap      = var.memory_swap
  }

  operating_system {
    type             = var.os_type
    template_file_id = var.template_file_id
  }

  lifecycle {
    ignore_changes = [
      description, # Preserve live Proxmox notes on adopted containers.
      operating_system[0].template_file_id,
      disk,
      mount_point
    ]
  }

  dynamic "network_interface" {
    for_each = var.network_interfaces
    content {
      name        = network_interface.value.name
      bridge      = network_interface.value.bridge
      enabled     = network_interface.value.enabled
      firewall    = lookup(network_interface.value, "firewall", null)
      mac_address = lookup(network_interface.value, "mac_address", null)
      mtu         = network_interface.value.mtu
      vlan_id     = lookup(network_interface.value, "vlan_id", null)
    }
  }

  dynamic "disk" {
    for_each = var.disks
    content {
      datastore_id = disk.value.datastore_id
      size         = disk.value.size
    }
  }

  dynamic "mount_point" {
    for_each = var.mount_points
    content {
      volume = mount_point.value.volume
      path   = mount_point.value.path
      size   = mount_point.value.size
      backup = mount_point.value.backup
    }
  }

  dynamic "console" {
    for_each = var.console != null ? [var.console] : []
    content {
      enabled   = console.value.enabled
      tty_count = console.value.tty_count
      type      = console.value.type
    }
  }

  dynamic "features" {
    for_each = var.features != null ? [var.features] : []
    content {
      fuse    = features.value.fuse
      keyctl  = features.value.keyctl
      mknod   = features.value.mknod
      nesting = features.value.nesting
      mount   = features.value.mount
    }
  }

  dynamic "device_passthrough" {
    for_each = var.device_passthroughs
    content {
      deny_write = lookup(device_passthrough.value, "deny_write", null)
      gid        = lookup(device_passthrough.value, "gid", null)
      mode       = lookup(device_passthrough.value, "mode", null)
      path       = device_passthrough.value.path
      uid        = lookup(device_passthrough.value, "uid", null)
    }
  }

  dynamic "startup" {
    for_each = var.startup != null ? [var.startup] : []
    content {
      order      = lookup(startup.value, "order", null)
      up_delay   = lookup(startup.value, "up_delay", null)
      down_delay = lookup(startup.value, "down_delay", null)
    }
  }
}
