#!/bin/bash
# Parte IV - Firewall UFW (deny by default). Ejecutar: sudo bash scripts/04_firewall.sh
source "$(dirname "$0")/00_variables.sh"
OUT="$EVID_DIR/firewall/04_firewall.txt"
{
echo "### Firewall - $(date)"
apt -y install ufw
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
# SSH solo desde la red administrativa (si usan SSH para administrar)
ufw allow from "$ADMIN_NET" to any port 22 proto tcp comment 'SSH solo red admin'
ufw allow 80/tcp  comment 'HTTP usuarios'
ufw allow 443/tcp comment 'HTTPS usuarios'
ufw logging medium
ufw --force enable
echo; ufw status numbered
echo; ufw status verbose
echo; echo "### Prueba: puerto bloqueado (desde OTRA máquina del lab):  nmap -p 21,23,3306,8080 $SERVER_IP  -> filtered"
} 2>&1 | tee "$OUT"
cp /etc/ufw/user.rules "$REPO_DIR/configuracion/firewall/user.rules" 2>/dev/null
cp "$0" "$REPO_DIR/configuracion/firewall/ufw-rules.sh" 2>/dev/null
