# DAKboard VNC Kiosk for Proxmox

Automated installer for DAKboard display using VNC server in an LXC container.

## Installation

Run on your Proxmox host:
```bash
bash -c "$(wget -qLO - https://raw.githubusercontent.com/jacobcapper/ProxmoxScripts/main/install-dakboard.sh)"
```

## What it does

- Creates a Debian 12 LXC container
- Installs X server, VNC server, and Chromium
- Configures Chromium in kiosk mode to display DAKboard
- Exposes VNC on port 5900

## Pi Zero 2 W Client Setup

On your Pi Zero 2 W:
```bash
sudo apt install xtightvncviewer

nano ~/.xinitrc
```

Add:
```bash
#!/bin/sh
xset s off
xset -dpms
xset s noblank
exec vncviewer -fullscreen -viewonly CONTAINER_IP:5900
```

Enable auto-login and auto-start X as described in the main setup.

## Configuration

Default VNC password: `dakboard`

Change it in the container:
```bash
pct enter CONTAINER_ID
x11vnc -storepasswd /root/.vncpasswd
systemctl restart dakboard-kiosk
```

## Update

Run the installer again with the same CT ID and select "Update" when prompted.
