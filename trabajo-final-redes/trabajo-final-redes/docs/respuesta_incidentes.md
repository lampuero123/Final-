# Plan de respuesta a incidentes — Servidor HTTP

**Incidente simulado:** múltiples intentos de acceso al servidor web: escaneo de rutas (404) y fuerza bruta contra `/admin` desde una IP interna del laboratorio.

| Fase | Acciones | Comando / Evidencia |
|---|---|---|
| 1. Identificar | Alerta de monitoreo / usuario reporta lentitud o intentos | `08_monitoreo.sh`, `tail -f /var/log/apache2/access.log` |
| 2. Analizar | IP origen, hora, puerto (80/443), recurso, usuario, volumen | `sudo bash scripts/09_incidente.sh` |
| 3. Contener | Bloquear IP en UFW y Fail2ban | `sudo bash scripts/09_incidente.sh contener IP` |
| 4. Erradicar | Verificar que no hubo accesos 200 a `/admin`; cambiar contraseña; revisar archivos modificados | `awk '$9==200' access.log`, `find /var/www -mmin -60` |
| 5. Recuperar | Confirmar servicio operativo, retirar bloqueos justificados | `curl -sk https://IP`, `systemctl status apache2` |
| 6. Documentar | Línea de tiempo, evidencias, impacto | informe sección 13 |
| 7. Prevenir | Fail2ban, límites de tasa, 2FA/VPN para /admin, SIEM | ver mejoras propuestas |

## Preguntas del enunciado (sección 13)
1. ¿Qué ocurrió? 2. ¿Cuándo? 3. ¿IP origen? 4. ¿Puerto? 5. ¿Servicio? 6. ¿Usuario? 7. ¿Evidencias en logs? 8. ¿Impacto? 9. ¿Contención? 10. ¿Prevención? → responder con las salidas reales de `09_incidente.sh`.
