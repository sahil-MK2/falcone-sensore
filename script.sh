#!/bin/bash
# install_falcon.sh
# CrowdStrike Falcon Sensor installation script for Ubuntu
# Can be run directly after downloading from GitHub

set -euo pipefail

# ----------------------------
# Functions
# ----------------------------

check_root() {
    if [[ $EUID -ne 0 ]]; then
        echo "This script must be run as root. Use sudo."
        exit 1
    fi
}

install_prerequisites() {
    echo "[INFO] Updating packages and installing prerequisites..."
    apt-get update -y
    apt-get install -y wget curl gnupg lsb-release
}

download_falcon() {
    echo "[INFO] Downloading Falcon Sensor package..."
    wget -O /tmp/falcon-sensor.deb "$FALCON_DEB_URL"
}

install_falcon() {
    echo "[INFO] Installing Falcon Sensor..."
    dpkg -i /tmp/falcon-sensor.deb || apt-get install -f -y
}

configure_cid() {
    echo "[INFO] Configuring CrowdStrike CID..."
    /opt/CrowdStrike/falconctl -s -f --cid="$CID"
}

start_service() {
    echo "[INFO] Enabling and starting falcon-sensor service..."
    systemctl enable falcon-sensor
    systemctl start falcon-sensor
    systemctl status falcon-sensor --no-pager
}

# ----------------------------
# Main Script
# ----------------------------

check_root

# Get CID from user input
if [[ $# -eq 0 ]]; then
    read -rp "Enter your CrowdStrike CID: " CID
else
    CID="$1"
fi

# Get Falcon Sensor URL from user input
if [[ $# -lt 2 ]]; then
    read -rp "Enter Falcon Sensor .deb download URL: " FALCON_DEB_URL
else
    FALCON_DEB_URL="$2"
fi

install_prerequisites
download_falcon
install_falcon
configure_cid
start_service

echo "[SUCCESS] CrowdStrike Falcon Sensor installation completed!"
