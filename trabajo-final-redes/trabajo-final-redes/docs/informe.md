# Trabajo Final — Administración, Seguridad y Monitoreo de Servicios de Red

**Universidad:** [COMPLETAR]  **Curso:** Redes y Comunicación de Datos
**Grupo:** 2 — HTTP :80  **Docente:** [COMPLETAR]  **Fecha:** [COMPLETAR]
**Integrantes:** [COMPLETAR]

> Convención: cada `[EVIDENCIA]` se reemplaza por captura + comando + resultado + interpretación (ver sección 21 del enunciado). Los hallazgos marcados *(esperado)* deben confirmarse con la salida real de `02_auditoria.sh antes`; si no se confirman, corrígelos.

## 1. Introducción
Una organización cuenta con un servidor web Apache funcionando, implementado en el examen parcial. Una auditoría inicial detectó posibles problemas de seguridad. Este trabajo audita el servicio, lo endurece, lo protege con firewall y control de acceso, analiza su tráfico, lo monitorea y simula y responde a un incidente, demostrando con evidencias que está protegido.

## 2. Objetivos
**General:** implementar y administrar de forma segura un servidor web HTTP aplicando hardening, control de acceso, firewall, monitoreo, análisis de tráfico, auditoría y respuesta a incidentes.
**Específicos:** (1) verificar el servicio, (2) identificar puertos y servicios, (3) analizar la configuración, (4) identificar riesgos, (5) hardening, (6) firewall, (7) control de acceso, (8) análisis con Wireshark, (9) análisis de logs, (10) detectar actividad sospechosa, (11) pruebas controladas, (12) mitigación, (13) verificar disponibilidad posterior, (14) documentar.

## 3. Arquitectura de red
![Topología de red](topologia.png)

![Arquitectura de seguridad](arquitectura.png)
Host Windows `192.168.32.1` ↔ VMware NAT ↔ VM Ubuntu `192.168.32.133` (Apache 2.4.66). [EVIDENCIA: `ip a` en VM y en Windows]

## 4. Implementación inicial (examen parcial)
Apache 2.4.66 instalado con `apt install apache2`, servicio `active (running)` y `enabled`; página HTML "Servidor HTTP" en `/var/www/html/index.html`. Prueba desde Windows: `curl -v 192.168.32.133` → `HTTP/1.1 200 OK`, `Server: Apache/2.4.66 (Ubuntu)`.
[EVIDENCIA: capturas de `systemctl status apache2` y `curl -v`]

## 5. Inventario y reconocimiento (Parte I)
| Elemento | Valor |
|---|---|
| IP / Nombre | 192.168.32.133 / bg |
| SO / versión | Ubuntu [versión] (`hostnamectl`) |
| Servicio | apache2 2.4.66, unit `apache2.service` |
| Puertos | 80/tcp (`ss -tulpn`) [confirmar otros] |
| Procesos | PID principal + 2 workers (usuario `www-data`) |
| Config | `/etc/apache2/apache2.conf`, `sites-enabled/`, `conf-enabled/` |
| Logs | `/var/log/apache2/access.log`, `error.log` |
| Dependencias | libapr1, libaprutil1, libpcre2, openssl |
[EVIDENCIA: salida de `01_inventario.sh`]

## 6. Auditoría de seguridad (Parte II)
Respuestas a las preguntas del enunciado (confirmar con evidencia):
- **Puertos expuestos:** 80 (¿y otros? ver `ss`/`nmap`). Solo 80/443 son necesarios.
- **Quién accede:** cualquiera, sin firewall *(esperado)*.
- **Cifrado:** no, HTTP en claro *(esperado)*.
- **Información expuesta:** cabecera `Server: Apache/2.4.66 (Ubuntu)` y `ETag` (visibles en el `curl -v` de la captura). Páginas de error con firma de versión *(esperado)*.
- **Configuraciones inseguras:** TRACE habilitado por defecto, sin cabeceras de seguridad, aviso AH00558 (sin ServerName), sin límites de petición *(esperado)*.
- **Contraseñas:** no hay autenticación en el servicio (`/admin` se crea en el hardening).
- **Logs:** sí, `access.log` y `error.log`; fallo de acceso → 401/403/404 registrado con IP, fecha y recurso.
[EVIDENCIA: `02_auditoria_antes.txt`]

## 7. Vulnerabilidades y riesgos
| # | Riesgo | Probabilidad | Impacto | Nivel | Recomendación |
|---|---|---|---|---|---|
| R1 | Tráfico HTTP sin cifrar (credenciales/datos visibles) | Alta | Alto | **Crítico** | HTTPS/TLS + redirección + HSTS |
| R2 | Sin firewall (todos los puertos accesibles) | Alta | Alto | **Crítico** | UFW deny by default |
| R3 | Divulgación de versión (`Server`, `ETag`, firma de errores) | Alta | Medio | Alto | `ServerTokens Prod`, `ServerSignature Off`, `FileETag None` |
| R4 | Método TRACE / métodos innecesarios | Media | Medio | Medio | `TraceEnable Off`, `LimitExcept GET POST HEAD` |
| R5 | Falta de cabeceras de seguridad (XSS, clickjacking, MIME sniffing) | Media | Medio | Medio | `X-Frame-Options`, CSP, `nosniff`, etc. |
| R6 | Listado de directorios / contenido por defecto (`/icons`, `/manual`) | Media | Medio | Medio | `Options -Indexes`, retirar contenido |
| R7 | Sin límites ante fuerza bruta/escaneos/DoS lento | Media | Alto | Alto | Fail2ban, `RequestReadTimeout`, límites de petición |
| R8 | Permisos excesivos en docroot/config | Baja | Alto | Medio | Propietario root, 644/755, `go-w` |
| R9 | Autenticación débil si se usa Basic sobre HTTP | Alta | Alto | **Crítico** | Basic solo bajo HTTPS + restricción por IP + contraseña fuerte |
| R10 | Logs sin monitoreo activo | Media | Medio | Medio | Script de monitoreo + revisión periódica |

## 8. Hardening (Parte III)
Aplicado con `scripts/03_hardening.sh` y `configuracion/servidor/security-hardening.conf`.
- **SO:** `apt update/upgrade`, unattended-upgrades, política de contraseñas (`minlen=12`), revisión de usuarios y grupos, permisos de `/etc/apache2` (root, sin escritura para otros), `.htpasswd` 640.
- **Servicio:** ocultar versión, TRACE off, solo GET/POST/HEAD, `-Indexes -ExecCGI -FollowSymLinks`, `AllowOverride None`, bloqueo de `.git/.env/.bak`, timeouts y límites (`Timeout 30`, `LimitRequestBody 1 MB`, `RequestReadTimeout`), cabeceras de seguridad, ServerName definido.
- **Control de acceso:** `/admin` con autenticación Basic **y** restricción por IP (`Require ip`).
[EVIDENCIA: `03_hardening.txt`, `apache2ctl configtest` → Syntax OK, `curl -I` antes/después]

## 9. Firewall (Parte IV)
Política: **deny by default**.
```
ufw default deny incoming / allow outgoing
22/tcp ALLOW 192.168.32.0/24   (administración)
80/tcp ALLOW                   (HTTP → redirige a HTTPS)
443/tcp ALLOW                  (HTTPS)
```
Justificación: solo se expone lo necesario; SSH únicamente a la red administrativa.
Demostración: conexión permitida (`curl https://IP` → 200) y bloqueada (`nmap -Pn -p 21,23,3306 IP` → *filtered*; registros `UFW BLOCK` en `/var/log/ufw.log`).
[EVIDENCIA: `ufw status numbered`, nmap, log UFW]

## 10. Análisis de tráfico (Parte V)
Captura con `tcpdump -i ens33 -w` y análisis con Wireshark (filtros `http`, `tcp.port==80`, `http.authorization`).
| Campo | Valor observado |
|---|---|
| IP origen | 192.168.32.1 (Windows) |
| IP destino | 192.168.32.133 |
| Puerto origen / destino | efímero (p. ej. 42014) / 80 |
| Protocolo | TCP / HTTP 1.1 |
| Info | `GET / HTTP/1.1`, `Host`, `User-Agent: curl/8.22.0`, respuesta `200 OK`, `Server: Apache/2.4.66` |
| Información sensible | Cabecera `Authorization: Basic ...` (Base64, decodificable); versión del servidor; contenido de la página |
[EVIDENCIA: capturas de Wireshark: handshake TCP, GET/200, Follow HTTP Stream, Authorization decodificada]

## 11. Comunicación segura (Parte VI)
**¿Qué obtiene un atacante que captura el tráfico HTTP?** Todo: URLs, cabeceras, cookies, contenido y credenciales Basic (Base64 ≠ cifrado: `echo ... | base64 -d`). Puede además modificar respuestas (MITM).
**Alternativa:** HTTPS (TLS 1.2/1.3) en :443: confidencialidad, integridad y autenticación del servidor. Configuración: certificado (autofirmado en laboratorio; Let's Encrypt en producción), TLS antiguos deshabilitados, redirección 301, HSTS.
| | HTTP :80 | HTTPS :443 |
|---|---|---|
| Cifrado | No | Sí (TLS) |
| Credenciales en captura | Visibles | Ocultas |
| Integridad | No | Sí |
| Wireshark | Se lee el stream | Solo "Application Data" |
[EVIDENCIA: captura TLS vs HTTP, `openssl s_client`]

## 12. Pruebas de seguridad (Parte VII)
Solo contra la VM del laboratorio (`07_pruebas.sh` aborta si el destino no es red privada).
| Prueba | Antes | Esperado después |
|---|---|---|
| Nmap puertos | [resultado] | solo 22*(red admin)*, 80, 443 |
| Cabecera Server | versión completa | `Apache` sin versión |
| TRACE/PUT/DELETE | 200/… | 403/405 |
| Directorios `/icons`, `/manual`, `/.git` | [resultado] | 403/404 |
| `/admin` sin credenciales | 200/404 | 401 |
| `/admin` credencial incorrecta | — | 401 |
| HTTP → HTTPS | no | 301 |
| Cabeceras de seguridad | faltan | presentes |
| Carga controlada (`ab -n 200 -c 10`) | — | 0 fallos, servicio disponible |
[EVIDENCIA: `07_pruebas_despues.txt`, diff antes/después]

## 13. Monitoreo y logs (Partes IX y X)
**Logs:** Apache `access.log` (formato combined: IP, fecha/hora, método/URL, código, bytes, referer, user-agent), `error.log`; autenticación `/var/log/auth.log`; firewall `/var/log/ufw.log`; Fail2ban `/var/log/fail2ban.log`; sistema `journalctl -u apache2`.
Ejemplo (campos mínimos): Fecha/Hora=`[20/Nov/2026:23:36:31]` · IP origen=`192.168.32.1` · IP destino=`192.168.32.133:80` · Usuario=`-`/`admin` · Servicio=Apache · Acción=`GET /` · Resultado=`200`.
[EVIDENCIA: líneas reales de cada log]
**Monitoreo** (`08_monitoreo.sh`, cron cada 5 min): disponibilidad (HTTP 200), CPU, memoria, disco, procesos apache2, conexiones establecidas, puertos 80/443 en escucha, estado de apache2/fail2ban/ufw.
**Indicadores de salud:** `apache2 active`, HTTP 200/301, CPU < 80 %, memoria < 85 %, disco < 85 %, procesos apache ≥ 2, 80/443 escuchando, sin picos anormales de 4xx/401.
[EVIDENCIA: `top`, `free -h`, `df -h`, `ss -tulpn`, `systemctl status`]

## 14. Incidente de seguridad (Partes VIII y XI)
**Escenario:** múltiples intentos de acceso al servidor: escaneo de rutas inexistentes y fuerza bruta a `/admin`, generados con `simular_incidente.sh` desde `[IP]`.
| Pregunta | Respuesta (completar con `09_incidente.sh`) |
|---|---|
| ¿Qué ocurrió? | Escaneo de rutas (404) + intentos de login (401) |
| ¿Cuándo? | [hora inicial – final] |
| IP origen | [IP] |
| Puerto atacado | 443 (y 80) |
| Servicio afectado | Apache / `/admin` |
| Usuario utilizado | `admin` |
| Evidencias en logs | `access.log` (401/404), `fail2ban.log`, `ufw.log` |
| Impacto | [ninguno / degradación / acceso]: verificar que no hay 200 a `/admin` |
| Contención | Ban automático Fail2ban + `ufw deny from IP` |
| Prevención | ver sección 15 |

**Procedimiento (7 fases):** Identificar → Analizar → Contener → Erradicar → Recuperar → Documentar → Prevenir (detalle en `docs/respuesta_incidentes.md`).
[EVIDENCIA: salida del análisis, `fail2ban-client status apache-404`, servicio verificado tras la contención]

## 15. Mejoras propuestas
Certificado de CA real (Let's Encrypt), WAF (ModSecurity + OWASP CRS), límite de tasa (mod_evasive/mod_qos), VPN o 2FA para `/admin`, SIEM/centralización de logs (rsyslog/ELK/Wazuh), reverse proxy, backups y plan de recuperación, escaneo periódico de vulnerabilidades (Nikto/OpenVAS), AppArmor, CIS Benchmark de Apache.

## 16. Conclusiones
[Redactar con tus resultados medidos: qué riesgos se corrigieron y cómo lo comprobaron.]

**Reflexión final (riesgos que permanecen):** (1) certificado autofirmado: no hay validación de identidad ante usuarios reales; (2) Fail2ban y UFW no frenan un DDoS distribuido; (3) Basic Auth es débil frente a credenciales filtradas, falta 2FA; (4) no hay WAF, así que ataques a nivel de aplicación (SQLi/XSS) siguen sin filtrarse; (5) los logs viven en la misma máquina: un atacante con root podría borrarlos; (6) no hay copias de seguridad ni alta disponibilidad (un único servidor). Siguiente etapa: WAF, certificado de CA, logging remoto, 2FA/VPN, backups y pruebas de penetración periódicas.

## 17. Referencias
- Apache HTTP Server Documentation 2.4 — Security Tips: https://httpd.apache.org/docs/2.4/misc/security_tips.html
- CIS Apache HTTP Server Benchmark.
- OWASP Secure Headers Project.
- Documentación de UFW, Fail2ban, Wireshark y Mozilla Observatory/SSL guidelines.
