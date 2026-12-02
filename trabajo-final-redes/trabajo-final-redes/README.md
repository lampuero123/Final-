# Trabajo Final — Grupo 2: HTTP :80 (Auditoría y hardening de un servidor web)

Servidor: Apache 2.4.66 sobre Ubuntu (VMware Workstation).
Ámbito: **solo red de laboratorio** (VM propia / red NAT de VMware).

## Cómo usar este repositorio
1. Copia el repo a la VM (`scp`, carpeta compartida o `git clone`).
2. Edita las variables al inicio de `scripts/00_variables.sh` (IP de la VM, interfaz, red admin).
3. Ejecuta los scripts **en orden**, guardando cada salida en `evidencias/` (cada script ya lo hace con `tee`).
4. Completa `docs/informe.md` pegando evidencias donde dice `[EVIDENCIA]` y exporta a PDF (`docs/informe.pdf`).
5. Sigue `docs/guia_paso_a_paso.md`.

## Estructura
- `docs/` informe, arquitectura, guía, plan de respuesta a incidentes
- `configuracion/` archivos de Apache, UFW y Fail2ban aplicados
- `scripts/` automatización (inventario, auditoría, hardening, firewall, HTTPS, pruebas, monitoreo, incidente)
- `evidencias/` salidas, capturas y pcap

## Orden de scripts
| # | Script | Parte del enunciado |
|---|--------|---------------------|
| 1 | `01_inventario.sh` | Parte I |
| 2 | `02_auditoria.sh` | Parte II (ANTES del hardening) |
| 3 | `03_hardening.sh` | Parte III |
| 4 | `04_firewall.sh` | Parte IV |
| 5 | `05_https.sh` | Parte VI |
| 6 | `06_fail2ban.sh` | Partes VIII/XI (mitigación) |
| 7 | `07_pruebas.sh` | Parte VII (DESPUÉS del hardening) |
| 8 | `08_monitoreo.sh` | Parte X |
| 9 | `09_incidente.sh` | Partes VIII, IX, XI |

## Documentos adicionales
- `docs/guion_demo.md` guion de la demostración (10 puntos)
- `docs/reparto_tareas.md` reparto sugerido entre integrantes
- `docs/informe.pdf` borrador del informe (regenerar tras completar `informe.md`; ver `docs/guia_paso_a_paso.md`)
- `configuracion/servidor/index.html` página del servidor
