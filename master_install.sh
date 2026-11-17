#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

# Redirigir toda la salida a pantalla y al archivo de log simultáneamente
exec > >(tee -a "$LOG_FILE") 2>&1

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

echo "[----- Inicio de la Instalación: $(date) -----]"

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

# Comprobar si se esta ejecutando como root o con privilegios elevados
if [ "$EUID" -ne 0 ]; then
    echo -e "${ROJO}[ FAIL ] ${RESET}Error: Este script debe ejecutarse como root (usa sudo)."
    exit 1
fi
echo -e "${VERDE}[ OK ] ${RESET}Permisos de root confirmados."

# Creacion del archivo tmp-folder para uso temporal y asi no saturar la ram
mkdir -p "$TEMP_DIR"
test