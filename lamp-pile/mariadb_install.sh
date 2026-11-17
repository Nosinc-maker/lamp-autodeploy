#!/bin/bash

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${ROJO}[ FAIL ] ${RESET}Error: Este script debe ejecutarse como root (usa sudo)."
    exit 1
fi

echo -e "${VERDE}[ OK ] ${RESET}Permisos de root confirmados."
