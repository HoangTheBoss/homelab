locals {
  # Enable all three 8 GiB K3s control-plane/worker nodes.
  enabled_k3s_vm_ids = ["301", "302", "303"]

  vms = {
    "100" = {
      name             = "xpenology-nas"
      node_name        = "proxmox"
      cpu_cores        = 8
      memory_dedicated = 8192
      tags             = []
      on_boot          = true
      cpu_type         = "host"
      scsi_hardware    = "virtio-scsi-single"
      machine          = "q35"
      keyboard_layout  = "en-us"
      os_type          = "l26"
      hostpcis = [
        {
          device = "hostpci0"
          id     = "0000:02:00.0"
          pcie   = true
          rombar = true
        }
      ]
      serial_devices = [
        {
          device = "socket"
        }
      ]
      network_devices = [
        {
          bridge      = "vmbr1"
          mac_address = "BC:24:11:40:4E:6C"
          firewall    = true
        }
      ]
      disks = [
        {
          datastore_id = "local-ssd"
          interface    = "sata0"
          size         = 2
          iothread     = false
        }
      ]
      startup = {
        order    = 2
        up_delay = 120
      }
    }
    # K3s Cluster Server Nodes (70GB disk for OS + Longhorn replicas)
    "301" = {
      name             = "k3s-01"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 8192
      tags             = ["k3s", "control-plane", "worker"]
      on_boot          = true
      cpu_type         = "host"
      scsi_hardware    = "virtio-scsi-single"
      machine          = "q35"
      agent            = { enabled = true, type = "virtio" }
      os_type          = "l26"
      network_devices = [
        {
          bridge      = "vmbr1"
          mac_address = "BC:24:11:30:01:01"
          firewall    = true
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          interface    = "scsi0"
          size         = 70
          iothread     = true
          ssd          = true
          discard      = "on"
          file_id      = proxmox_download_file.ubuntu_cloud_image.id
        }
      ]
      initialization = {
        datastore_id      = "local-zfs"
        user_data_file_id = proxmox_virtual_environment_file.k3s_cloud_init.id
        ip_configs = [
          {
            ipv4 = {
              address = "10.17.2.11/22"
              gateway = "10.17.0.1"
            }
          }
        ]
        dns = {
          servers = ["10.17.0.53"]
        }
      }
    }
    "302" = {
      name             = "k3s-02"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 8192
      tags             = ["k3s", "control-plane", "worker"]
      on_boot          = true
      cpu_type         = "host"
      scsi_hardware    = "virtio-scsi-single"
      machine          = "q35"
      agent            = { enabled = true, type = "virtio" }
      os_type          = "l26"
      network_devices = [
        {
          bridge      = "vmbr1"
          mac_address = "BC:24:11:30:01:02"
          firewall    = true
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          interface    = "scsi0"
          size         = 70
          iothread     = true
          ssd          = true
          discard      = "on"
          file_id      = proxmox_download_file.ubuntu_cloud_image.id
        }
      ]
      initialization = {
        datastore_id      = "local-zfs"
        user_data_file_id = proxmox_virtual_environment_file.k3s_cloud_init.id
        ip_configs = [
          {
            ipv4 = {
              address = "10.17.2.12/22"
              gateway = "10.17.0.1"
            }
          }
        ]
        dns = {
          servers = ["10.17.0.53"]
        }
      }
    }
    "303" = {
      name             = "k3s-03"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 8192
      tags             = ["k3s", "control-plane", "worker"]
      on_boot          = true
      cpu_type         = "host"
      scsi_hardware    = "virtio-scsi-single"
      machine          = "q35"
      agent            = { enabled = true, type = "virtio" }
      os_type          = "l26"
      network_devices = [
        {
          bridge      = "vmbr1"
          mac_address = "BC:24:11:30:01:03"
          firewall    = true
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          interface    = "scsi0"
          size         = 70
          iothread     = true
          ssd          = true
          discard      = "on"
          file_id      = proxmox_download_file.ubuntu_cloud_image.id
        }
      ]
      initialization = {
        datastore_id      = "local-zfs"
        user_data_file_id = proxmox_virtual_environment_file.k3s_cloud_init.id
        ip_configs = [
          {
            ipv4 = {
              address = "10.17.2.13/22"
              gateway = "10.17.0.1"
            }
          }
        ]
        dns = {
          servers = ["10.17.0.53"]
        }
      }
    }
  }

  lxcs = {
    "102" = {
      name             = "syncthing"
      node_name        = "proxmox"
      cpu_cores        = 1
      memory_dedicated = 1024
      tags             = ["community-script", "sync"]
      description      = "<div align='center'>\n  <a href='https://Helper-Scripts.com' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Syncthing LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://ko-fi.com/community_scripts' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/&#x2615;-Buy us a coffee-blue' alt='spend Coffee' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = true
      memory_swap      = 0
      unprivileged     = true
      protection       = false
      started          = true
      os_type          = "debian"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.1.175/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 128
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
    }
    "105" = {
      name             = "debian-test"
      node_name        = "proxmox"
      cpu_cores        = 20
      memory_dedicated = 16384
      tags             = []
      on_boot          = false
      memory_swap      = 512
      unprivileged     = true
      protection       = false
      started          = false
      os_type          = "ubuntu"
      dns = {
        servers = ["10.17.0.53"]
      }
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          firewall     = true
          ipv4_address = "10.17.2.105/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 64
        }
      ]
      mount_points = [
        {
          volume = "/mnt/jellyfin"
          path   = "/mnt/jellyfin"
          size   = "0"
          backup = false
        }
      ]
      features = {
        nesting = true
      }
    }
    "106" = {
      name             = "debian-minecraft"
      node_name        = "proxmox"
      cpu_cores        = 12
      memory_dedicated = 16384
      tags             = ["community-script", "os"]
      description      = "<div align='center'>\n  <a href='https://Helper-Scripts.com' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Debian LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://ko-fi.com/community_scripts' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/&#x2615;-Buy us a coffee-blue' alt='spend Coffee' />\n    </a>\n  </p>\n  \n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = false
      memory_swap      = 0
      unprivileged     = true
      protection       = false
      started          = false
      os_type          = "debian"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.2.30/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 50
        }
      ]
      mount_points = [
        {
          volume = "local-ssd:vm-106-disk-0"
          path   = "/mnt/ssd-budamcinf"
          size   = "32G"
          backup = true
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
    }
    "107" = {
      name             = "debian-minecraft2"
      node_name        = "proxmox"
      cpu_cores        = 8
      memory_dedicated = 16384
      tags             = ["community-script", "os"]
      network_interfaces = [{
        name         = "eth0"
        bridge       = "vmbr1"
        mac_address  = "BC:24:11:AE:EC:EA"
        ipv4_address = "10.17.2.31/22"
        ipv4_gateway = "10.17.0.1"
      }]
      disks = [{
        datastore_id = "local-zfs"
        size         = 16
      }]
      mount_points = [{
        volume = "local-ssd:vm-107-disk-0"
        path   = "/mnt/ssd-budamcinf"
        size   = "32G"
        backup = true
      }]
      features = {
        keyctl  = true
        nesting = true
      }
    }

    "108" = {
      name             = "debian-hytale"
      node_name        = "proxmox"
      cpu_cores        = 8
      memory_dedicated = 8192
      tags             = ["community-script", "os"]
      description      = "<div align='center'>\n  <a href='https://Helper-Scripts.com' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Debian LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://ko-fi.com/community_scripts' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/&#x2615;-Buy us a coffee-blue' alt='spend Coffee' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = false
      memory_swap      = 512
      unprivileged     = true
      protection       = false
      started          = false
      os_type          = "debian"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.2.40/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 8
        }
      ]
      mount_points = [
        {
          volume = "local-ssd:vm-108-disk-0"
          path   = "/mnt/budahytale-ssd"
          size   = "32G"
          backup = true
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
    }
    "109" = {
      name             = "jellyfin"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 8192
      tags             = ["community-script", "media"]
      description      = "<div align='center'>\n  <a href='https://community-scripts.org' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Jellyfin LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://community-scripts.org/donate' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/❤️-Sponsoring%20%26%20Donations-FF5E5B' alt='Sponsoring and donations' />\n    </a>\n  </p>\n\n  <p style='margin: 12px 0;'>\n    <a href='https://community-scripts.org/scripts/jellyfin' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/📦-Open%20Script%20Page-00617f' alt='Open script page' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = true
      memory_swap      = 0
      unprivileged     = true
      protection       = false
      started          = true
      os_type          = "ubuntu"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.2.109/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 32
        }
      ]
      mount_points = [
        {
          volume = "/mnt/jellyfin"
          path   = "/mnt/jellyfin"
          size   = "0"
          backup = false
        },
        {
          volume = "local-ssd:vm-109-disk-0"
          path   = "/mnt/ssd"
          size   = "32G"
          backup = true
        }
      ]
      device_passthroughs = [
        {
          path = "/dev/nvidia0"
          gid  = 44
        },
        {
          path = "/dev/nvidiactl"
          gid  = 44
        },
        {
          path = "/dev/nvidia-modeset"
          gid  = 44
        },
        {
          path = "/dev/nvidia-uvm"
          gid  = 44
        },
        {
          path = "/dev/nvidia-uvm-tools"
          gid  = 44
        }
      ]
      features = {
        keyctl  = true
        nesting = true
        mount   = ["nfs"]
      }
    }
    "110" = {
      name             = "budasecretsanta"
      node_name        = "proxmox"
      cpu_cores        = null # The live CT has no explicit CPU limit.
      memory_dedicated = 1024
      tags             = ["community-script", "os"]
      network_interfaces = [{
        name         = "eth0"
        bridge       = "vmbr1"
        mac_address  = "BC:24:11:DE:AB:59"
        ipv4_address = "10.17.2.110/22"
        ipv4_gateway = "10.17.0.1"
      }]
      disks = [{
        datastore_id = "local-zfs"
        size         = 4
      }]
      features = {
        keyctl  = true
        nesting = true
      }
    }

    "111" = {
      name             = "proxmox-backup-server"
      node_name        = "proxmox"
      cpu_cores        = 2
      memory_dedicated = 2048
      tags             = ["backup", "community-script"]
      start_on_boot    = false
      started          = false
      network_interfaces = [{
        name         = "eth0"
        bridge       = "vmbr1"
        mac_address  = "BC:24:11:80:09:3B"
        ipv4_address = "10.17.0.111/22"
        ipv4_gateway = "10.17.0.1"
      }]
      disks = [{
        datastore_id = "local-zfs"
        size         = 200
      }]
      features = {
        keyctl  = true
        nesting = true
      }
    }

    "900" = {
      name             = "postgresql"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 4096
      tags             = ["database", "debian"]
      description      = "<div align='center'>\n  <a href='https://community-scripts.org' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>PostgreSQL LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://community-scripts.org/donate' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/❤️-Sponsoring%20%26%20Donations-FF5E5B' alt='Sponsoring and donations' />\n    </a>\n  </p>\n\n  <p style='margin: 12px 0;'>\n    <a href='https://community-scripts.org/scripts/postgresql' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/📦-Open%20Script%20Page-00617f' alt='Open script page' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = false
      memory_swap      = 512
      unprivileged     = true
      protection       = true
      started          = false
      os_type          = "debian"
      startup = {
        order = 3
      }
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.1.90/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-zfs"
          size         = 20
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
    }
    "901" = {
      name             = "valkey"
      node_name        = "proxmox"
      cpu_cores        = 4
      memory_dedicated = 4096
      tags             = ["database", "debian"]
      description      = "<div align='center'>\n  <a href='https://community-scripts.org' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Valkey LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://community-scripts.org/donate' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/❤️-Sponsoring%20%26%20Donations-FF5E5B' alt='Sponsoring and donations' />\n    </a>\n  </p>\n\n  <p style='margin: 12px 0;'>\n    <a href='https://community-scripts.org/scripts/valkey' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/📦-Open%20Script%20Page-00617f' alt='Open script page' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = false
      memory_swap      = 512
      unprivileged     = true
      protection       = true
      started          = false
      os_type          = "debian"
      startup = {
        order = 3
      }
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr1"
          ipv4_address = "10.17.1.91/22"
          ipv4_gateway = "10.17.0.1"
        }
      ]
      disks = [
        {
          datastore_id = "local-ssd"
          size         = 4
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
    }
  }

  pvedge_vms = {
    "100" = {
      name             = "openwrt-geofront"
      node_name        = "pvedge"
      cpu_cores        = 2
      cpu_affinity     = "2-3"
      memory_dedicated = 512
      tags             = []
      on_boot          = true
      protection       = true
      cpu_type         = "host"
      scsi_hardware    = "virtio-scsi-single"
      machine          = "q35"
      bios             = "ovmf"
      vga              = { type = "serial0" }
      agent = {
        enabled = true
        trim    = true
      }
      os_type = "l26"
      startup = {
        order = 0
      }
      efi_disk = {
        datastore_id      = "local-btrfs"
        pre_enrolled_keys = false
      }
      hostpcis = [
        {
          device = "hostpci0"
          id     = "0000:04:00.0"
          pcie   = true
          rombar = false
        }
      ]
      serial_devices = [
        {
          device = "socket"
        }
      ]
      network_devices = [
        {
          bridge      = "vmbr0"
          mac_address = "BC:24:11:B7:8F:3D"
          queues      = 2
        }
      ]
      disks = [
        {
          datastore_id = "local-btrfs"
          interface    = "scsi0"
          iothread     = true
          ssd          = true
          discard      = "ignore"
        }
      ]
      rng = {
        source = "/dev/urandom"
      }
      watchdog = {
        model   = "i6300esb"
        action  = "none"
        enabled = false
      }
    }
  }

  pvedge_lxcs = {
    "101" = {
      name             = "caddy"
      node_name        = "pvedge"
      cpu_cores        = 2
      memory_dedicated = 2048
      memory_swap      = 512
      tags             = ["community-script", "webserver"]
      description      = "<div align='center'>\n  <a href='https://community-scripts.org' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Caddy LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://community-scripts.org/donate' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/❤️-Sponsoring%20%26%20Donations-FF5E5B' alt='Sponsoring and donations' />\n    </a>\n  </p>\n\n  <p style='margin: 12px 0;'>\n    <a href='https://community-scripts.org/scripts/caddy' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/📦-Open%20Script%20Page-00617f' alt='Open script page' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = true
      unprivileged     = true
      protection       = true
      started          = true
      os_type          = "debian"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr0"
          mac_address  = "BC:24:11:32:4B:66"
          ipv4_address = "10.17.1.10/22"
          ipv4_gateway = "10.17.0.1"
          vlan_id      = 17
        }
      ]
      disks = [
        {
          datastore_id = "local-btrfs"
          size         = 6
        }
      ]
      mount_points = [
        {
          volume = "/mirror"
          path   = "/mnt/linuxmirror"
          size   = "0"
          backup = false
        }
      ]
      features = {
        keyctl  = true
        nesting = true
      }
      startup = {
        order = 1
      }
    }
    "102" = {
      name             = "adguard"
      node_name        = "pvedge"
      cpu_cores        = 2
      memory_dedicated = 1024
      memory_swap      = 512
      tags             = ["adblock", "community-script"]
      description      = "<div align='center'>\n  <a href='https://community-scripts.org' target='_blank' rel='noopener noreferrer'>\n    <img src='https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/images/logo-81x112.png' alt='Logo' style='width:81px;height:112px;'/>\n  </a>\n\n  <h2 style='font-size: 24px; margin: 20px 0;'>Adguard LXC</h2>\n\n  <p style='margin: 16px 0;'>\n    <a href='https://community-scripts.org/donate' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/❤️-Sponsoring%20%26%20Donations-FF5E5B' alt='Sponsoring and donations' />\n    </a>\n  </p>\n\n  <p style='margin: 12px 0;'>\n    <a href='https://community-scripts.org/scripts/adguard' target='_blank' rel='noopener noreferrer'>\n      <img src='https://img.shields.io/badge/📦-Open%20Script%20Page-00617f' alt='Open script page' />\n    </a>\n  </p>\n\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-github fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>GitHub</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-comments fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/discussions' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Discussions</a>\n  </span>\n  <span style='margin: 0 10px;'>\n    <i class=\"fa fa-exclamation-circle fa-fw\" style=\"color: #f5f5f5;\"></i>\n    <a href='https://github.com/community-scripts/ProxmoxVE/issues' target='_blank' rel='noopener noreferrer' style='text-decoration: none; color: #00617f;'>Issues</a>\n  </span>\n</div>\n"
      on_boot          = true
      unprivileged     = true
      protection       = false
      started          = true
      os_type          = "debian"
      network_interfaces = [
        {
          name         = "eth0"
          bridge       = "vmbr0"
          mac_address  = "BC:24:11:C6:07:9C"
          ipv4_address = "10.17.0.53/22"
          ipv4_gateway = "10.17.0.1"
          vlan_id      = 17
        }
      ]
      disks = [
        {
          datastore_id = "local-btrfs"
          size         = 2
        }
      ]
      startup = {
        order = 2
      }
      features = {
        keyctl  = true
        nesting = true
      }
    }
  }

  k3s_ssh_keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJAZJH7ZTx767b7jz2y9yKN5Iqs8mT+9sZxcv1M16M74 hoangn22.fhn@LPP00355155A.fsoft.fpt.vn"
  ]
}
