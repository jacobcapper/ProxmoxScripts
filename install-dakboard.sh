#!/usr/bin/env bash
source <(curl -s https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/build.func)
# Copyright (c) 2025 Jacob Capper
# License: MIT

function header_info {
clear
cat <<"HEADER"
    ____  ___    __ __ ____                      __
   / __ \/   |  / //_// __ )____  ____ __________/ /
  / / / / /| | / ,<  / __  / __ \/ __ `/ ___/ __  / 
 / /_/ / ___ |/ /| |/ /_/ / /_/ / /_/ / /  / /_/ /  
/_____/_/  |_/_/ |_/_____/\____/\__,_/_/   \__,_/   
                                                     
        VNC Kiosk Display
HEADER
}
header_info
echo -e "Loading..."
APP="DAKboard"
var_disk="8"
var_cpu="2"
var_ram="2048"
var_os="debian"
var_version="12"
var_unprivileged="0"

variables
color
catch_errors

function default_settings() {
  CT_TYPE="0"
  PW=""
  CT_ID=$NEXTID
  HN=$NSAPP
  DISK_SIZE="$var_disk"
  CORE_COUNT="$var_cpu"
  RAM_SIZE="$var_ram"
  BRG="vmbr0"
  NET="dhcp"
  GATE=""
  APT_CACHER=""
  APT_CACHER_IP=""
  DISABLEIP6="no"
  MTU=""
  SD=""
  NS=""
  MAC=""
  VLAN=""
  SSH="no"
  VERB="no"
  echo_default
}

function update_script() {
header_info
if [[ ! -d /root ]]; then msg_error "No ${APP} Installation Found!"; exit; fi
msg_info "Updating ${APP} LXC"
apt-get update &>/dev/null
apt-get -y upgrade &>/dev/null
msg_ok "Updated ${APP} LXC"
msg_info "Restarting DAKboard Service"
systemctl restart dakboard-kiosk
msg_ok "Restarted DAKboard Service"
msg_ok "Updated Successfully"
exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${APP} should be reachable via VNC at:
         ${BL}vnc://${IP}:5900${CL} \n"
echo -e "Default VNC Password: ${BL}dakboard${CL}"
echo -e "Change it with: ${BL}x11vnc -storepasswd /root/.vncpasswd${CL}\n"
