#!/bin/bash
# Parte VI - HTTPS con certificado autofirmado (laboratorio) + redirección + HSTS
set -e
source "$(dirname "$0")/00_variables.sh"
OUT="$EVID_DIR/pruebas/05_https.txt"
{
a2enmod ssl headers rewrite
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/apache-lab.key -out /etc/ssl/certs/apache-lab.crt \
  -subj "/C=PE/O=Lab Redes/CN=servidor-http.lab"
chmod 600 /etc/ssl/private/apache-lab.key
cp "$REPO_DIR/configuracion/servidor/lab-ssl.conf" /etc/apache2/sites-available/lab-ssl.conf
cp "$REPO_DIR/configuracion/servidor/000-default.conf" /etc/apache2/sites-available/000-default.conf
a2ensite lab-ssl
apache2ctl configtest && systemctl reload apache2
echo "### Verificación"; curl -skI "https://$SERVER_IP"; curl -sI "http://$SERVER_IP" | head -3
echo; openssl s_client -connect "$SERVER_IP:443" -tls1_2 </dev/null 2>/dev/null | grep -E 'Protocol|Cipher'
echo; echo "Prueba TLS antiguo (debe FALLAR):"; openssl s_client -connect "$SERVER_IP:443" -tls1 </dev/null 2>&1 | grep -iE 'alert|error|handshake' | head -2
} 2>&1 | tee "$OUT"
