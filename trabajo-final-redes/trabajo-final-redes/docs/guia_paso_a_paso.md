# Guía de ejecución (en este orden)

Requisitos en la VM: `sudo apt install -y nmap apache2-utils tcpdump git`.

1. **Edita** `scripts/00_variables.sh` (IP con `ip a`, interfaz, red admin).
2. **Inventario** — `sudo bash scripts/01_inventario.sh` → toma capturas del resultado.
3. **Auditoría ANTES** — `bash scripts/02_auditoria.sh antes`. Guarda las capturas de: versión expuesta, TRACE, cabeceras faltantes, sin HTTPS, sin firewall.
4. **Captura de tráfico HTTP (vulnerabilidad)**
   - En la VM: `sudo tcpdump -i ens33 port 80 -w evidencias/wireshark/http_claro.pcap`
   - Desde Windows: `curl -u admin:1234 http://IP/admin/` (sin hardening, o antes de HTTPS) y abre el .pcap en Wireshark. Filtros: `http`, `http.authorization`, `tcp.port==80`. Sigue el flujo (clic derecho → Follow → HTTP Stream). Aquí se ve la credencial en Base64 → `echo YWRtaW46MTIzNA== | base64 -d`.
5. **Hardening** — `sudo bash scripts/03_hardening.sh`.
6. **Firewall** — `sudo bash scripts/04_firewall.sh` (¡tener acceso por consola de VMware por si te bloqueas!). Prueba desde Windows: `nmap -Pn -p 21,23,80,443 IP` (80/443 abiertos, el resto filtrado).
7. **HTTPS** — `sudo bash scripts/05_https.sh`. Captura de nuevo con tcpdump en el puerto 443 y muestra en Wireshark que el contenido va cifrado (TLS) y ya no se ve la credencial.
8. **Fail2ban** — `sudo bash scripts/06_fail2ban.sh`.
9. **Auditoría DESPUÉS** — `bash scripts/02_auditoria.sh despues` y compara con "antes" (`diff`).
10. **Pruebas** — desde Windows (Git Bash/WSL) o segunda VM: `bash scripts/07_pruebas.sh`.
11. **Monitoreo** — `bash scripts/08_monitoreo.sh`; opcional cron. Captura `top`, `free -h`, `df -h`, `systemctl status apache2`.
12. **Incidente** — desde otra máquina `bash scripts/simular_incidente.sh`; en la VM `sudo bash scripts/09_incidente.sh`; contener: `sudo bash scripts/09_incidente.sh contener IP_ATACANTE`. Verifica con `sudo fail2ban-client status apache-404`.
13. **Informe** — completa `docs/informe.md` (cada `[EVIDENCIA]` con captura + interpretación) y exporta a PDF (VS Code "Markdown PDF", pandoc o Word).
14. **Git** — `git init && git add . && git commit -m "Trabajo final G2" ` y súbelo.

## Aviso importante
Si la VM tiene una sola interfaz con IP DHCP, tras reiniciar la IP puede cambiar: vuelve a revisar `ip a`.
Si el firewall te bloquea el acceso, desde la consola de VMware: `sudo ufw disable`.
