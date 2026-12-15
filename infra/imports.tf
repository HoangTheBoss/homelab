# Existing guests on the primary host; plan their adoption, never recreate them.
import {
  to = module.proxmox_lxc["107"].proxmox_virtual_environment_container.this
  id = "proxmox/107"
}

import {
  to = module.proxmox_lxc["110"].proxmox_virtual_environment_container.this
  id = "proxmox/110"
}

import {
  to = module.proxmox_lxc["111"].proxmox_virtual_environment_container.this
  id = "proxmox/111"
}
