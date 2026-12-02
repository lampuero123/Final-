#!/bin/bash
# Parte X - Monitoreo. Uso: bash scripts/08_monitoreo.sh   (o cron cada 5 min)
# cron:  */5 * * * * /ruta/scripts/08_monitoreo.sh >> /var/log/monitoreo_http.log 2>&1
CODE=$(curl -sk -o /dev/null -m 5 -w "%{http_code}" https://localhost/)
CPU=$(top -bn1 | awk '/Cpu\(s\)/{print 100-$8}')
MEM=$(free | awk '/Mem:/{printf "%.1f", $3/$2*100}')
DISK=$(df / | awk 'NR==2{print $5}')
CONN=$(ss -tn state established '( sport = :80 or sport = :443 )' | tail -n +2 | wc -l)
PROCS=$(pgrep -c apache2)
SVC=$(systemctl is-active apache2)
P80=$(ss -tln | grep -c ':80 ');  P443=$(ss -tln | grep -c ':443 ')
F2B=$(systemctl is-active fail2ban 2>/dev/null)
UFW=$(ufw status | head -1)
echo "$(date '+%F %T') svc=$SVC http=$CODE cpu=${CPU}% mem=${MEM}% disk=$DISK conn=$CONN procs=$PROCS p80=$P80 p443=$P443 f2b=$F2B ufw='$UFW'"
[ "$SVC" != "active" ] && echo "ALERTA: apache2 caído"
[ "$CODE" != "200" ] && [ "$CODE" != "301" ] && echo "ALERTA: respuesta HTTP anormal ($CODE)"
[ "${MEM%.*}" -gt 85 ] && echo "ALERTA: memoria > 85%"
[ "${DISK%\%}" -gt 85 ] && echo "ALERTA: disco > 85%"
