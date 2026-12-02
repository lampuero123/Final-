# Arquitectura y topología

```
 ┌─────────────────────────┐        VMware NAT (VMnet8) 192.168.32.0/24
 │ Host Windows (ACER)     │ 192.168.32.1
 │ curl, navegador, Wireshark, nmap, simular_incidente.sh │
 └───────────┬─────────────┘
             │
 ┌───────────▼─────────────┐
 │ VM Ubuntu "bg"          │ 192.168.32.133
 │  UFW (deny by default)  │
 │  Fail2ban               │
 │  Apache 2.4.66          │  :80 (redirige) / :443 TLS
 │  Logs /var/log/apache2  │
 └─────────────────────────┘
```
Se debe exportar a `docs/arquitectura.png` y `docs/topologia.png` (draw.io / diagrams.net).

## Flujo de procesamiento de una petición
Cliente → UFW (¿puerto permitido?) → Fail2ban (¿IP baneada?) → Apache (TLS, método, ruta, autenticación) → log.
