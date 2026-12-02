#!/bin/bash
# Parte II - Auditoría de seguridad (ejecutar ANTES del hardening; guarda "antes")
# Uso: bash scripts/02_auditoria.sh [antes|despues]
source "$(dirname "$0")/00_variables.sh"
TAG="${1:-antes}"
OUT="$EVID_DIR/auditoria/02_auditoria_$TAG.txt"
U="http://$TARGET"
{
echo "### Auditoría ($TAG) - $(date)"
echo; echo "## 1. Cabeceras de respuesta (¿expone versión?)"; curl -sI "$U"
echo; echo "## 2. Métodos permitidos (OPTIONS)"; curl -sI -X OPTIONS "$U" | grep -i '^allow' || echo "sin cabecera Allow"
echo; echo "## 3. TRACE habilitado?"; curl -s -o /dev/null -w "TRACE -> HTTP %{http_code}\n" -X TRACE "$U"
echo; echo "## 4. PUT / DELETE"; for m in PUT DELETE; do curl -s -o /dev/null -w "$m -> HTTP %{http_code}\n" -X $m "$U/prueba.txt"; done
echo; echo "## 5. Listado de directorios"; for p in /icons/ /manual/ /server-status /server-info /admin/ /.git/ /backup/; do curl -s -o /dev/null -w "$p -> HTTP %{http_code}\n" "$U$p"; done
echo; echo "## 6. Página de error (¿filtra versión?)"; curl -s "$U/noexiste" | tail -5
echo; echo "## 7. Cabeceras de seguridad presentes"
for h in X-Content-Type-Options X-Frame-Options Content-Security-Policy Referrer-Policy Strict-Transport-Security Permissions-Policy; do
  curl -sIk "$U" | grep -qi "^$h" && echo "[OK]   $h" || echo "[FALTA] $h"
done
echo; echo "## 8. HTTPS disponible?"; curl -sk -o /dev/null -w "https:443 -> HTTP %{http_code}\n" "https://$TARGET" || echo "443 cerrado"
echo; echo "## 9. Permisos docroot / config"; ls -ld /var/www/html /etc/apache2 /etc/apache2/apache2.conf 2>/dev/null; find /var/www -perm -o+w 2>/dev/null
echo; echo "## 10. Firewall"; ufw status verbose 2>/dev/null
echo; echo "## 11. Logs"; ls -la /var/log/apache2/; tail -5 /var/log/apache2/access.log 2>/dev/null
echo; echo "## 12. Nmap (puertos/servicios)"; command -v nmap >/dev/null && nmap -sV -p- "$TARGET" || echo "nmap no instalado"
echo; echo "## 13. Fail2ban"; systemctl is-active fail2ban 2>/dev/null || echo "no instalado"
} 2>&1 | tee "$OUT"
