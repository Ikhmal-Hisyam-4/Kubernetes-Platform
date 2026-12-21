#!/bin/bash
set -euo pipefail

# This runs on every boot, so stop here if k3s is already installed.
[ -f /etc/systemd/system/k3s-agent.service ] && exit 0

# The GCP firewall already filters traffic; firewalld would block k3s.
systemctl disable --now firewalld 2>/dev/null || true

curl -sfL https://get.k3s.io | K3S_URL="https://${server_private_ip}:6443" K3S_TOKEN="${k3s_token}" INSTALL_K3S_EXEC="agent --node-name=${node_name}" sh -
