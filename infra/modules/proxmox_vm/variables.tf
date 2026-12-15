variable "node_name" {
  description = "The name of the Proxmox node."
  type        = string
}

variable "vm_id" {
  description = "The ID of the VM."
  type        = number
}

variable "name" {
  description = "The name of the VM."
  type        = string
}

variable "description" {
  description = "The description of the VM."
  type        = string
  default     = null
}

variable "cpu_cores" {
  description = "The number of CPU cores."
  type        = number
  default     = 1
}

variable "cpu_type" {
  description = "The CPU type."
  type        = string
  default     = "host"
}

variable "cpu_affinity" {
  description = "Optional host CPU affinity for the VM."
  type        = string
  default     = null
}

variable "memory_dedicated" {
  description = "The amount of memory in MB."
  type        = number
  default     = 1024
}

variable "memory_floating" {
  description = "The floating memory in megabytes (balloon)."
  type        = number
  default     = null
}


variable "scsi_hardware" {
  description = "The SCSI hardware controller."
  type        = string
  default     = "virtio-scsi-single"
}

variable "machine" {
  description = "The machine type."
  type        = string
  default     = "q35"
}

variable "bios" {
  description = "The BIOS implementation."
  type        = string
  default     = null
}

variable "vga" {
  description = "The VGA configuration."
  type = object({
    type      = string
    memory    = optional(number)
    clipboard = optional(string)
  })
  default = null
}

variable "tags" {
  description = "Tags for the VM."
  type        = list(string)
  default     = []
}

variable "agent" {
  description = "QEMU agent configuration."
  type = object({
    enabled = optional(bool, false)
    type    = optional(string, "virtio")
    trim    = optional(bool, false)
  })
  default = null
}

variable "on_boot" {
  description = "Whether to start the VM on boot."
  type        = bool
  default     = true
}

variable "protection" {
  description = "Whether to protect the VM against deletion."
  type        = bool
  default     = false
}

variable "keyboard_layout" {
  description = "Keyboard layout."
  type        = string
  default     = null
}

variable "network_devices" {
  description = "Network devices configuration."
  type = list(object({
    bridge      = string
    mac_address = optional(string)
    firewall    = optional(bool, false)
    queues      = optional(number)
  }))
  default = []
}

variable "disks" {
  description = "Disks configuration."
  type = list(object({
    datastore_id = string
    interface    = string
    size         = optional(number)
    iothread     = optional(bool, false)
    file_id      = optional(string)
    ssd          = optional(bool)
    discard      = optional(string)
    speed = optional(object({
      iops_read            = optional(number)
      iops_read_burstable  = optional(number)
      iops_write           = optional(number)
      iops_write_burstable = optional(number)
      read                 = optional(number)
      read_burstable       = optional(number)
      write                = optional(number)
      write_burstable      = optional(number)
    }))
  }))
  default = []
}

variable "initialization" {
  description = "Cloud-Init initialization configuration."
  type = object({
    datastore_id         = optional(string)
    user_data_file_id    = optional(string)
    network_data_file_id = optional(string)
    user_account = optional(object({
      username = optional(string)
      password = optional(string)
      keys     = optional(list(string))
    }))
    dns = optional(object({
      servers = optional(list(string))
      domain  = optional(string)
    }))
    ip_configs = optional(list(object({
      ipv4 = optional(object({
        address = optional(string)
        gateway = optional(string)
      }))
    })))
  })
  default = null
}

variable "efi_disk" {
  description = "EFI disk configuration."
  type = object({
    datastore_id      = string
    file_format       = optional(string, "raw")
    pre_enrolled_keys = optional(bool, true)
    type              = optional(string, "4m")
  })
  default = null
}

variable "hostpcis" {
  description = "Host PCI passthrough configuration."
  type = list(object({
    device = string
    id     = string
    pcie   = optional(bool, true)
    rombar = optional(bool, true)
  }))
  default = []
}

variable "os_type" {
  description = "The OS type."
  type        = string
  default     = "l26"
}

variable "startup" {
  description = "Startup and shutdown behavior."
  type        = any
  default     = null
}

variable "serial_devices" {
  description = "Serial devices configuration."
  type = list(object({
    device = optional(string)
  }))
  default = []
}

variable "rng" {
  description = "The RNG configuration."
  type = object({
    source    = string
    max_bytes = optional(number)
    period    = optional(number)
  })
  default = null
}

variable "watchdog" {
  description = "The watchdog configuration."
  type = object({
    action  = optional(string, "reset")
    enabled = optional(bool, true)
    model   = optional(string, "i6300esb")
  })
  default = null
}
