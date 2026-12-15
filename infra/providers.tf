terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.106.0"
    }
  }
}

provider "proxmox" {
  # default provider for primary host (proxmox - 10.17.0.30:8006)
  # endpoint, username, and password configured via PROXMOX_VE_* env vars
  insecure = true
}

variable "pvedge_endpoint" {
  description = "The endpoint for the pvedge node."
  type        = string
  default     = "https://10.17.0.28:8006/"
}

provider "proxmox" {
  alias    = "pvedge"
  endpoint = var.pvedge_endpoint
  # username and password automatically fallback to PROXMOX_VE_USERNAME and PROXMOX_VE_PASSWORD
  insecure = true
}
