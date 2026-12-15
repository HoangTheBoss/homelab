resource "proxmox_virtual_environment_vm" "this" {
  name            = var.name
  description     = var.description
  node_name       = var.node_name
  vm_id           = var.vm_id
  tags            = var.tags
  on_boot         = var.on_boot
  protection      = var.protection
  machine         = var.machine
  keyboard_layout = var.keyboard_layout
  bios            = var.bios

  dynamic "vga" {
    for_each = var.vga != null ? [var.vga] : []
    content {
      type      = vga.value.type
      memory    = lookup(vga.value, "memory", null)
      clipboard = lookup(vga.value, "clipboard", null)
    }
  }

  scsi_hardware = var.scsi_hardware

  dynamic "agent" {
    for_each = var.agent != null ? [var.agent] : []
    content {
      enabled = agent.value.enabled
      type    = agent.value.type
      trim    = agent.value.trim
    }
  }

  cpu {
    cores    = var.cpu_cores
    type     = var.cpu_type
    affinity = var.cpu_affinity
  }

  memory {
    dedicated = var.memory_dedicated
    floating  = var.memory_floating
  }

  dynamic "network_device" {
    for_each = var.network_devices
    content {
      bridge      = network_device.value.bridge
      mac_address = network_device.value.mac_address
      firewall    = network_device.value.firewall
      queues      = lookup(network_device.value, "queues", null)
    }
  }

  dynamic "disk" {
    for_each = var.disks
    content {
      datastore_id = disk.value.datastore_id
      interface    = disk.value.interface
      size         = disk.value.size
      iothread     = disk.value.iothread
      file_id      = disk.value.file_id
      ssd          = lookup(disk.value, "ssd", null)
      discard      = lookup(disk.value, "discard", null)

      dynamic "speed" {
        for_each = lookup(disk.value, "speed", null) != null ? [disk.value.speed] : []
        content {
          iops_read            = lookup(speed.value, "iops_read", null)
          iops_read_burstable  = lookup(speed.value, "iops_read_burstable", null)
          iops_write           = lookup(speed.value, "iops_write", null)
          iops_write_burstable = lookup(speed.value, "iops_write_burstable", null)
          read                 = lookup(speed.value, "read", null)
          read_burstable       = lookup(speed.value, "read_burstable", null)
          write                = lookup(speed.value, "write", null)
          write_burstable      = lookup(speed.value, "write_burstable", null)
        }
      }
    }
  }

  dynamic "initialization" {
    for_each = var.initialization != null ? [var.initialization] : []
    content {
      datastore_id         = initialization.value.datastore_id
      user_data_file_id    = initialization.value.user_data_file_id
      network_data_file_id = initialization.value.network_data_file_id

      dynamic "user_account" {
        for_each = lookup(initialization.value, "user_account", null) != null ? [initialization.value.user_account] : []
        content {
          username = lookup(user_account.value, "username", null)
          password = lookup(user_account.value, "password", null)
          keys     = lookup(user_account.value, "keys", null)
        }
      }

      dynamic "dns" {
        for_each = initialization.value.dns != null ? [initialization.value.dns] : []
        content {
          servers = dns.value.servers
          domain  = dns.value.domain
        }
      }

      dynamic "ip_config" {
        for_each = initialization.value.ip_configs != null ? initialization.value.ip_configs : []
        content {
          dynamic "ipv4" {
            for_each = ip_config.value.ipv4 != null ? [ip_config.value.ipv4] : []
            content {
              address = ipv4.value.address
              gateway = ipv4.value.gateway
            }
          }
        }
      }
    }
  }

  dynamic "efi_disk" {
    for_each = var.efi_disk != null ? [var.efi_disk] : []
    content {
      datastore_id      = efi_disk.value.datastore_id
      file_format       = lookup(efi_disk.value, "file_format", "raw")
      pre_enrolled_keys = lookup(efi_disk.value, "pre_enrolled_keys", true)
      type              = lookup(efi_disk.value, "type", "4m")
    }
  }

  dynamic "hostpci" {
    for_each = var.hostpcis
    content {
      device = hostpci.value.device
      id     = hostpci.value.id
      pcie   = lookup(hostpci.value, "pcie", true)
      rombar = lookup(hostpci.value, "rombar", true)
    }
  }

  operating_system {
    type = var.os_type
  }

  dynamic "startup" {
    for_each = var.startup != null ? [var.startup] : []
    content {
      order      = lookup(startup.value, "order", null)
      up_delay   = lookup(startup.value, "up_delay", null)
      down_delay = lookup(startup.value, "down_delay", null)
    }
  }

  dynamic "serial_device" {
    for_each = var.serial_devices
    content {
      device = serial_device.value.device
    }
  }

  dynamic "rng" {
    for_each = var.rng != null ? [var.rng] : []
    content {
      source    = rng.value.source
      max_bytes = lookup(rng.value, "max_bytes", null)
      period    = lookup(rng.value, "period", null)
    }
  }

  dynamic "watchdog" {
    for_each = var.watchdog != null ? [var.watchdog] : []
    content {
      action  = lookup(watchdog.value, "action", "reset")
      enabled = lookup(watchdog.value, "enabled", true)
      model   = lookup(watchdog.value, "model", "i6300esb")
    }
  }
}
