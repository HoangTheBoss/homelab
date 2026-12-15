module "proxmox_vm" {
  source = "./modules/proxmox_vm"
  for_each = {
    for id, vm in local.vms : id => vm if !contains(vm.tags, "k3s") || contains(local.enabled_k3s_vm_ids, id)
  }

  vm_id            = tonumber(each.key)
  name             = each.value.name
  description      = lookup(each.value, "description", null)
  node_name        = each.value.node_name
  cpu_cores        = each.value.cpu_cores
  cpu_type         = lookup(each.value, "cpu_type", "host")
  memory_dedicated = each.value.memory_dedicated
  scsi_hardware    = lookup(each.value, "scsi_hardware", "virtio-scsi-single")
  machine          = lookup(each.value, "machine", "q35")
  agent            = lookup(each.value, "agent", null)
  on_boot          = lookup(each.value, "on_boot", true)
  keyboard_layout  = lookup(each.value, "keyboard_layout", null)
  tags             = each.value.tags

  network_devices = lookup(each.value, "network_devices", [
    {
      bridge   = "vmbr1"
      firewall = true
    }
  ])

  disks           = lookup(each.value, "disks", [])
  initialization  = lookup(each.value, "initialization", null)
  efi_disk        = lookup(each.value, "efi_disk", null)
  hostpcis        = lookup(each.value, "hostpcis", [])
  os_type         = lookup(each.value, "os_type", "l26")
  startup         = lookup(each.value, "startup", null)
  memory_floating = lookup(each.value, "memory_floating", null)
  serial_devices  = lookup(each.value, "serial_devices", [])
  bios            = lookup(each.value, "bios", null)
  vga             = lookup(each.value, "vga", null)
  rng             = lookup(each.value, "rng", null)
  watchdog        = lookup(each.value, "watchdog", null)
}

module "proxmox_lxc" {
  source   = "./modules/proxmox_lxc"
  for_each = local.lxcs

  vm_id            = tonumber(each.key)
  name             = each.value.name
  description      = lookup(each.value, "description", null)
  node_name        = each.value.node_name
  cpu_cores        = each.value.cpu_cores
  memory_dedicated = each.value.memory_dedicated
  memory_swap      = lookup(each.value, "memory_swap", 512)
  tags             = each.value.tags
  unprivileged     = lookup(each.value, "unprivileged", true)
  start_on_boot    = lookup(each.value, "start_on_boot", lookup(each.value, "on_boot", true))
  started          = lookup(each.value, "started", true)
  protection       = lookup(each.value, "protection", false)
  os_type          = lookup(each.value, "os_type", "debian")
  template_file_id = lookup(each.value, "template_file_id", "local:vztmpl/debian-12-standard_12.2-1_amd64.tar.zst")

  network_interfaces = lookup(each.value, "network_interfaces", [
    {
      name   = "eth0"
      bridge = "vmbr1"
    }
  ])

  disks        = lookup(each.value, "disks", [])
  mount_points = lookup(each.value, "mount_points", [])

  # Use module defaults if not in locals
  console = contains(keys(each.value), "console") ? each.value.console : {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  features            = lookup(each.value, "features", null)
  dns                 = lookup(each.value, "dns", null)
  startup             = lookup(each.value, "startup", null)
  device_passthroughs = lookup(each.value, "device_passthroughs", [])
}

module "pvedge_vm" {
  source   = "./modules/proxmox_vm"
  for_each = local.pvedge_vms

  providers = {
    proxmox = proxmox.pvedge
  }

  vm_id            = tonumber(each.key)
  name             = each.value.name
  description      = lookup(each.value, "description", null)
  node_name        = each.value.node_name
  cpu_cores        = each.value.cpu_cores
  cpu_affinity     = lookup(each.value, "cpu_affinity", null)
  cpu_type         = lookup(each.value, "cpu_type", "host")
  memory_dedicated = each.value.memory_dedicated
  memory_floating  = lookup(each.value, "memory_floating", null)
  scsi_hardware    = lookup(each.value, "scsi_hardware", "virtio-scsi-single")
  machine          = lookup(each.value, "machine", "q35")
  bios             = lookup(each.value, "bios", null)
  vga              = lookup(each.value, "vga", null)
  agent            = lookup(each.value, "agent", null)
  on_boot          = lookup(each.value, "on_boot", true)
  protection       = lookup(each.value, "protection", false)
  keyboard_layout  = lookup(each.value, "keyboard_layout", null)
  tags             = lookup(each.value, "tags", [])

  network_devices = lookup(each.value, "network_devices", [])
  disks           = lookup(each.value, "disks", [])
  initialization  = lookup(each.value, "initialization", null)
  efi_disk        = lookup(each.value, "efi_disk", null)
  hostpcis        = lookup(each.value, "hostpcis", [])
  os_type         = lookup(each.value, "os_type", "l26")
  startup         = lookup(each.value, "startup", null)
  serial_devices  = lookup(each.value, "serial_devices", [])
  rng             = lookup(each.value, "rng", null)
  watchdog        = lookup(each.value, "watchdog", null)
}

module "pvedge_lxc" {
  source   = "./modules/proxmox_lxc"
  for_each = local.pvedge_lxcs

  providers = {
    proxmox = proxmox.pvedge
  }

  vm_id            = tonumber(each.key)
  name             = each.value.name
  description      = lookup(each.value, "description", null)
  node_name        = each.value.node_name
  cpu_cores        = each.value.cpu_cores
  memory_dedicated = each.value.memory_dedicated
  memory_swap      = lookup(each.value, "memory_swap", 512)
  tags             = lookup(each.value, "tags", [])
  unprivileged     = lookup(each.value, "unprivileged", true)
  start_on_boot    = lookup(each.value, "start_on_boot", lookup(each.value, "on_boot", true))
  started          = lookup(each.value, "started", true)
  protection       = lookup(each.value, "protection", false)
  os_type          = lookup(each.value, "os_type", "debian")
  template_file_id = lookup(each.value, "template_file_id", "local:vztmpl/debian-12-standard_12.2-1_amd64.tar.zst")

  network_interfaces = lookup(each.value, "network_interfaces", [])
  disks              = lookup(each.value, "disks", [])
  mount_points       = lookup(each.value, "mount_points", [])

  console = contains(keys(each.value), "console") ? each.value.console : {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  features            = lookup(each.value, "features", null)
  dns                 = lookup(each.value, "dns", null)
  startup             = lookup(each.value, "startup", null)
  device_passthroughs = lookup(each.value, "device_passthroughs", [])
}

# --- Cloud-Init & Cloud Images for K3s ---

resource "proxmox_virtual_environment_file" "k3s_cloud_init" {
  node_name    = "proxmox"
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    data = templatefile("${path.module}/cloud-init/k3s-ubuntu.yaml.tftpl", {
      ssh_keys = local.k3s_ssh_keys
    })
    file_name = "k3s-cloud-init.yaml"
  }
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  node_name    = "proxmox"
  datastore_id = "local"
  content_type = "iso"
  file_name    = "noble-server-cloudimg-amd64.img"
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}
