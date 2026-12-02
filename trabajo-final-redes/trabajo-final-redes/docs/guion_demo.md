# Guion de la demostración (10 puntos, ~10 min)

Antes de entrar: VM encendida, IP anotada, `ufw` activo, Wireshark abierto en el adaptador de la VM, una terminal en la VM y otra en Windows. Ten capturas de respaldo de cada paso.

| # | Punto | Qué mostrar | Comando / acción |
|---|-------|-------------|------------------|
| 1 | Arquitectura | Topología y capas de defensa | Abrir `docs/topologia.png` y `docs/arquitectura.png` |
| 2 | Servicio | Que el servidor funciona | Navegador a `https://IP` y `systemctl status apache2` |
| 3 | Vulnerabilidad | Un riesgo real (versión expuesta / HTTP en claro) | `bash scripts/02_auditoria.sh antes` o `curl -I http://IP` (antes del hardening: `Server: Apache/2.4.66`) |
| 4 | Protección | La solución aplicada | `curl -skI https://IP` → `Server: Apache` sin versión + cabeceras de seguridad; `apache2ctl -t` |
| 5 | Firewall | Reglas y bloqueo | `sudo ufw status numbered`; desde Windows `nmap -Pn -p 21,23,80,443 IP` |
| 6 | Monitoreo | Estado del servidor | `bash scripts/08_monitoreo.sh`, `top`, `free -h`, `df -h` |
| 7 | Logs | Actividad real | `sudo tail -n 5 /var/log/apache2/access.log` y explicar cada campo |
| 8 | Tráfico | Captura en Wireshark | HTTP en claro (filtro `http.authorization`) vs HTTPS cifrado (TLS) |
| 9 | Incidente | Qué pasó | Lanzar `simular_incidente.sh`, luego `sudo bash scripts/09_incidente.sh` |
| 10 | Respuesta | Mitigación | `sudo bash scripts/09_incidente.sh contener IP`; `sudo fail2ban-client status apache-404`; volver a abrir la web |

## Preguntas probables del docente (prepara respuesta)
- ¿Cómo sabes que tu servidor es seguro? → compara auditoría antes/después y las pruebas del punto 4–5.
- ¿Por qué Base64 no es cifrado? → se decodifica con `base64 -d` en la captura HTTP.
- ¿Qué hace `ServerTokens Prod`? ¿Y HSTS? ¿Por qué bloquear TRACE?
- ¿Qué diferencia hay entre UFW y Fail2ban? → UFW filtra por puerto/IP fija; Fail2ban banea según comportamiento en logs.
- ¿Qué riesgos quedan? → ver sección 16 del informe.
