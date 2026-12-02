#!/bin/bash
# Mitigación automática de intentos repetitivos / escaneos
source "$(dirname "$0")/00_variables.sh"
apt -y install fail2ban
cp "$REPO_DIR/configuracion/seguridad/jail.local" /etc/fail2ban/jail.local
cp "$REPO_DIR/configuracion/seguridad/apache-404.conf" /etc/fail2ban/filter.d/apache-404.conf
systemctl enable --now fail2ban
systemctl restart fail2ban
sleep 2
fail2ban-client status | tee "$EVID_DIR/logs/06_fail2ban_status.txt"
fail2ban-client status apache-404 | tee -a "$EVID_DIR/logs/06_fail2ban_status.txt"
