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

echo "[----- Inicio de la Instalación de Apache: $(date) -----]"

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

# Comprobar si se esta ejecutando como root o con privilegios elevados
if [ "$EUID" -ne 0 ]; then
    echo -e "${ROJO}[ FAIL ] ${RESET} Este script debe ejecutarse con privilegios."
    exit 1
fi
echo -e "${VERDE}[ OK ] ${RESET}Permisos privilegiados consedidos"

# Actualizacion de repositorios y actualizaciones

echo -e "${AMARILLO}[ IDE ] ${RESET}Actualizado Paquetes"
sudo apt update
sudo apt upgrade -y
echo -e "${VERDE}[ OK ] ${RESET}Paquetes Actualizados"

# Instalacion de Apache

echo -e "${AMARILLO}[ IDE ] ${RESET}Instalando Paquetes de Apache"
sudo apt install -y apache2
echo -e "${VERDE}[ OK ] ${RESET}Paquetes de Apache Instalados"

# 1. Comprobar que el binario de Apache existe y mostrar versión
if command -v apache2 >/dev/null 2>&1; then
    echo -e "${VERDE}[ OK ]${RESET} Binario Apache2 detectado:"
    apache2 -v | head -n 1
else
    echo -e "${ROJO}[ FAIL ]${RESET} No se encontró el ejecutable apache2."
    exit 1
fi

# Comprobación de estado
if systemctl is-active --quiet apache2; then
    echo -e "${VERDE}[ OK ]${RESET} Estado de Apache: ACTIVO."
    systemctl status apache2 --no-pager | grep -E "Loaded:|Active:|Main PID:"
else
    echo -e "${ROJO}[ FAIL ]${RESET} Estado de Apache: INACTIVO o con error."
    exit 1
fi

echo -e "${VERDE}[ OK ] ${RESET}apache_install finalizado correctamente."
echo "[----- Fin de la Instalación de Apache: $(date) -----]"

exit 0