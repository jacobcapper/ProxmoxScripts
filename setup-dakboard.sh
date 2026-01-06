#!/usr/bin/env bash

# Copyright (c) 2025 Jacob Capper
# License: MIT

source /dev/stdin <<< "$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt-get install -y \
  xorg \
  x11vnc \
  chromium \
  unclutter \
  curl \
  wget \
  ca-certificates
msg_ok "Installed Dependencies"

msg_info "Setting up VNC Server"
mkdir -p /root/.vnc
echo "dakboard" | x11vnc -storepasswd /root/.vncpasswd
msg_ok "VNC Server Configured"

DAKBOARD_URL="https://dakboard.com/app/screenPredefined?p=8da05d970cf4dfd3c72f1b675c8a5d68"

msg_info "Creating DAKboard Kiosk Script"
cat >/root/dakboard-kiosk.sh <<'KIOSK'
#!/bin/bash

# Kill existing processes
pkill X 2>/dev/null
pkill x11vnc 2>/dev/null
pkill chromium 2>/dev/null
sleep 2

# Start X server
Xorg :0 -nolisten tcp -ac &
sleep 5

export DISPLAY=:0

# Disable screensaver
xset s off
xset -dpms
xset s noblank

# Hide cursor
unclutter -idle 0 -root &

# Start VNC server
x11vnc -display :0 -forever -shared -rfbauth /root/.vncpasswd -rfbport 5900 &
sleep 3

# Launch Chromium
chromium --kiosk --no-memcheck --noerrdialogs --disable-infobars \
  --no-first-run --disable-session-crashed-bubble --incognito \
  --disable-gpu --disable-software-rasterizer --disable-dev-shm-usage \
  --disable-extensions --disable-background-networking --disable-sync \
  --disable-translate --disable-features=TranslateUI \
  --window-size=1920,1080 --window-position=0,0 \
  DAKBOARD_URL_PLACEHOLDER >> /var/log/chromium-kiosk.log 2>&1
KIOSK

# Replace placeholder with actual URL
sed -i "s|DAKBOARD_URL_PLACEHOLDER|$DAKBOARD_URL|g" /root/dakboard-kiosk.sh
chmod +x /root/dakboard-kiosk.sh
msg_ok "Created Kiosk Script"

msg_info "Creating Systemd Service"
cat >/etc/systemd/system/dakboard-kiosk.service <<'SERVICE'
[Unit]
Description=DAKboard VNC Kiosk
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
ExecStart=/root/dakboard-kiosk.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
SERVICE
msg_ok "Created Systemd Service"

msg_info "Starting DAKboard Kiosk Service"
systemctl daemon-reload
systemctl enable -q --now dakboard-kiosk.service
msg_ok "Started DAKboard Kiosk Service"

motd_ssh
customize

msg_info "Cleaning up"
$STD apt-get -y autoremove
$STD apt-get -y autoclean
msg_ok "Cleaned"
