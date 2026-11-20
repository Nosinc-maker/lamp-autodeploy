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
sudo apt install apache2
echo -e "${VERDE}[ OK ] ${RESET}Paquetes de Apache Instalados"

echo -e "${VERDE}[ OK ] ${RESET}apache_install finalizado correctamente."
echo "[----- Fin de la Instalación de Apache: $(date) -----]"

exit 0