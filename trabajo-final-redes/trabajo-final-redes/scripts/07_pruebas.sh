#!/bin/bash
# Parte VII - Pruebas de seguridad controladas (SOLO contra la VM del laboratorio)
# Ejecutar desde OTRA máquina (tu Windows con Git Bash/WSL, o una segunda VM): bash scripts/07_pruebas.sh
source "$(dirname "$0")/00_variables.sh"
case "$TARGET" in 192.168.*|10.*|172.16.*|172.2*|172.3*) ;; *) echo "TARGET no es red privada de laboratorio. Abortando."; exit 1;; esac
OUT="$EVID_DIR/pruebas/07_pruebas_despues.txt"
U="http://$TARGET"
{
echo "### Pruebas post-hardening - $(date)"
echo "## 1. Nmap servicios"; nmap -sV -p 1-1024,8080,8443 "$TARGET"
echo "## 2. Puertos que deben estar bloqueados"; nmap -Pn -p 21,23,25,3306,8080 "$TARGET"
echo "## 3. Cabeceras (no debe mostrar versión)"; curl -sI "$U"; curl -skI "https://$TARGET"
echo "## 4. Métodos peligrosos (esperado 403/405)"; for m in TRACE PUT DELETE; do curl -sk -o /dev/null -w "$m -> %{http_code}\n" -X $m "https://$TARGET/x.txt"; done
echo "## 5. Directorios (esperado 403/404)"; for p in /icons/ /manual/ /server-status /.git/ /.htaccess; do curl -sk -o /dev/null -w "$p -> %{http_code}\n" "https://$TARGET$p"; done
echo "## 6. /admin sin credenciales (esperado 401)"; curl -sk -o /dev/null -w "%{http_code}\n" "https://$TARGET/admin/"
echo "## 7. /admin con credenciales incorrectas (esperado 401)"; curl -sk -u admin:incorrecta -o /dev/null -w "%{http_code}\n" "https://$TARGET/admin/"
echo "## 8. HTTP redirige a HTTPS (esperado 301)"; curl -sI "$U" | head -3
echo "## 9. Cabeceras de seguridad"; for h in X-Content-Type-Options X-Frame-Options Content-Security-Policy Referrer-Policy Strict-Transport-Security Permissions-Policy; do curl -skI "https://$TARGET" | grep -qi "^$h" && echo "[OK] $h" || echo "[FALTA] $h"; done
echo "## 10. Disponibilidad bajo carga controlada (200 peticiones, 10 concurrentes)"; command -v ab >/dev/null && ab -n 200 -c 10 -k "$U/" | grep -E 'Requests per second|Failed|Time per request|Complete' || echo "instala apache2-utils (ab)"
echo "## 11. Servicio sigue funcionando"; curl -sk -o /dev/null -w "HTTPS -> %{http_code}\n" "https://$TARGET/"
} 2>&1 | tee "$OUT"
