# Jellyfin Media Server (Hardware Transcoding)

- **Host**: `proxmox` (`10.17.0.30`)
- **Container**: LXC `109` (`jellyfin`)
- **IP Address**: `10.17.1.109/22` on `vmbr1`
- **GPU Passthrough**:
  - NVIDIA GeForce GTX 1650 4GB (`/dev/nvidia0`, `/dev/nvidiactl`, `/dev/nvidia-uvm`, `/dev/nvidia-modeset`)
  - NVENC hardware transcoding enabled
- **Media Mounts**: NFS mounts from Synology NAS (`/mnt/media`)
