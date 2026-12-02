#!/bin/bash
# Parte III - Hardening. Ejecutar: sudo bash scripts/03_hardening.sh
set -e
source "$(dirname "$0")/00_variables.sh"
OUT="$EVID_DIR/auditoria/03_hardening.txt"
{
echo "### Hardening - $(date)"
echo "## Actualizando sistema"; apt update && apt -y upgrade
echo "## Backup de configuración"; cp -a /etc/apache2 /etc/apache2.bak.$(date +%F-%H%M)
echo "## Paquetes necesarios"; apt -y install apache2-utils unattended-upgrades
echo "## Módulos"; a2enmod headers rewrite reqtimeout
echo "## ServerName (corrige AH00558)"
echo "ServerName servidor-http.lab" > /etc/apache2/conf-available/servername.conf
a2enconf servername
echo "## Configuración de hardening"
cp "$REPO_DIR/configuracion/servidor/security-hardening.conf" /etc/apache2/conf-available/security-hardening.conf
a2enconf security-hardening
echo "## Desactivar página por defecto de seguridad duplicada"; a2disconf security 2>/dev/null || true
echo "## Permisos"
chown -R root:root /etc/apache2; chmod -R go-w /etc/apache2
chmod 750 /etc/apache2/conf-available /etc/apache2/sites-available
chown -R root:www-data /var/www/html; find /var/www/html -type d -exec chmod 755 {} \; ; find /var/www/html -type f -exec chmod 644 {} \;
chmod 640 /var/log/apache2/* 2>/dev/null || true
echo "## Quitar contenido por defecto innecesario"; rm -rf /var/www/html/index.html.bak
echo "## Control de acceso: /admin con autenticación + restricción de IP"
mkdir -p /var/www/html/admin
echo "<h1>Panel admin (lab)</h1>" > /var/www/html/admin/index.html
if [ ! -f /etc/apache2/.htpasswd ]; then
  echo "Crea el usuario admin (contraseña FUERTE, no la reutilices):"
  htpasswd -c /etc/apache2/.htpasswd admin
  chmod 640 /etc/apache2/.htpasswd; chown root:www-data /etc/apache2/.htpasswd
fi
sed "s#__ADMIN_NET__#$ADMIN_NET#g" "$REPO_DIR/configuracion/servidor/admin-access.conf" > /etc/apache2/conf-available/admin-access.conf
a2enconf admin-access
echo "## Validar y recargar"; apache2ctl configtest && systemctl reload apache2
echo "## Actualizaciones automáticas de seguridad"; dpkg-reconfigure -f noninteractive unattended-upgrades
echo "## Política de contraseñas (libpam-pwquality)"; apt -y install libpam-pwquality
grep -q minlen /etc/security/pwquality.conf || printf "minlen = 12\nminclass = 3\n" >> /etc/security/pwquality.conf
echo "## Usuarios con shell y grupos sudo"; grep -vE 'nologin|false' /etc/passwd; getent group sudo
echo "OK hardening aplicado"
} 2>&1 | tee "$OUT"
