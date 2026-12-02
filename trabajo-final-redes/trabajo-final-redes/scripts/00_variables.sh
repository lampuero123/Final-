#!/bin/bash
# EDITAR ANTES DE USAR
export SERVER_IP="192.168.32.133"       # IP de la VM (ip a)
export ADMIN_NET="192.168.32.0/24"      # red desde la que se permite SSH
export IFACE="ens33"                    # interfaz de red de la VM (ip a)
export EVID_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/evidencias"
export REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# SOLO se prueba contra la VM del laboratorio
export TARGET="$SERVER_IP"
