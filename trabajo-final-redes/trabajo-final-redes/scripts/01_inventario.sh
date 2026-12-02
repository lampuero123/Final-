#!/bin/bash
# Parte I - Inventario. Ejecutar: sudo bash scripts/01_inventario.sh
source "$(dirname "$0")/00_variables.sh"
OUT="$EVID_DIR/auditoria/01_inventario.txt"
{
echo "### FECHA"; date
echo; echo "### Host / SO";  hostnamectl; cat /etc/os-release
echo; echo "### IP"; ip a
echo; echo "### Puertos en escucha"; ss -tulpn
echo; echo "### Servicio apache2"; systemctl status apache2 --no-pager
echo; echo "### Procesos Apache"; ps aux | grep -E '[a]pache2'
echo; echo "### Usuario del servicio"; grep -E '^(User|Group)' /etc/apache2/envvars; id www-data
echo; echo "### Archivos abiertos por apache"; lsof -i -P -n | grep apache2
echo; echo "### Version"; apache2 -v; apache2 -V | head -20
echo; echo "### Modulos cargados"; apache2ctl -M
echo; echo "### Configuracion (archivos)"; ls -la /etc/apache2 /etc/apache2/sites-enabled /etc/apache2/conf-enabled
echo; echo "### Logs"; ls -la /var/log/apache2/
echo; echo "### Dependencias"; apt-cache depends apache2 | head -20
echo; echo "### Usuarios con shell"; grep -vE 'nologin|false' /etc/passwd
echo; echo "### Docroot"; ls -laR /var/www | head -50
echo; echo "### Nmap local"; command -v nmap >/dev/null && nmap -sV -p- localhost || echo "nmap no instalado (sudo apt install nmap)"
} 2>&1 | tee "$OUT"
