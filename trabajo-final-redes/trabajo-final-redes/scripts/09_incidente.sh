#!/bin/bash
# Partes VIII/IX/XI - Análisis de incidente a partir de logs
# Uso: sudo bash scripts/09_incidente.sh   |  sudo bash scripts/09_incidente.sh contener IP
source "$(dirname "$0")/00_variables.sh"
A=/var/log/apache2/access.log; E=/var/log/apache2/error.log
if [ "$1" == "contener" ] && [ -n "$2" ]; then
  ufw insert 1 deny from "$2" to any comment "Incidente $(date +%F)"
  fail2ban-client set apache-404 banip "$2" 2>/dev/null
  ufw status numbered | head -10; exit 0
fi
OUT="$EVID_DIR/logs/09_incidente.txt"
{
echo "### Análisis de incidente - $(date)"
echo "## Top 10 IP por peticiones";           awk '{print $1}' $A | sort | uniq -c | sort -rn | head
echo "## Códigos de respuesta por IP (4xx)";  awk '$9 ~ /^4/ {print $1, $9}' $A | sort | uniq -c | sort -rn | head
echo "## Intentos fallidos de autenticación (401)"; awk '$9==401 {print $1, $4, $7}' $A | tail -20
echo "## Recursos más buscados que no existen (404)"; awk '$9==404 {print $7}' $A | sort | uniq -c | sort -rn | head
echo "## User-Agents sospechosos"; awk -F'"' '{print $6}' $A | sort | uniq -c | sort -rn | head
echo "## Primera y última actividad por IP atacante"; for ip in $(awk '$9 ~ /^(401|404)/ {print $1}' $A | sort | uniq -c | sort -rn | head -3 | awk '{print $2}'); do echo "$ip  $(grep "^$ip " $A | head -1 | awk '{print $4}')  ->  $(grep "^$ip " $A | tail -1 | awk '{print $4}')"; done
echo "## Errores Apache recientes"; tail -20 $E
echo "## Bloqueos del firewall (UFW)"; grep 'UFW BLOCK' /var/log/ufw.log 2>/dev/null | tail -10 || journalctl -k | grep 'UFW BLOCK' | tail -10
echo "## Estado Fail2ban"; fail2ban-client status apache-404 2>/dev/null; fail2ban-client status apache-auth 2>/dev/null
} 2>&1 | tee "$OUT"
