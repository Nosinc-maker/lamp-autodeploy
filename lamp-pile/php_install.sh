#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

echo "[----- Inicio de la Instalación de PHP: $(date) -----]"

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${ROJO}[ FAIL ] ${RESET}Error: Este script debe ejecutarse como root (usa sudo)."
    exit 1
fi

echo -e "${VERDE}[ OK ] ${RESET}Permisos de root confirmados."

echo -e "${AMARILLO}[ IDE ] ${RESET}Actualizado Paquetes"
sudo apt update
sudo apt upgrade -y
echo -e "${VERDE}[ OK ] ${RESET}Paquetes Actualizados"

# Instalacion de PHP y modulos nesesarios extra para moodle
echo -e "${AMARILLO}[ IDE ] ${RESET}Instalando PHP y extensiones necesarias"
sudo apt install -y php libapache2-mod-php php-mysql
sudo apt install -y php-curl php-gd php-mbstring php-xml php-zip php-intl
# extension extra para moodle
sudo apt install -y php-opcache
sudo apt install -y php8.5-soap

# Comprobar que PHP está disponible y mostrar versión
if command -v php >/dev/null 2>&1; then
    echo -e "${VERDE}[ OK ] ${RESET}PHP instalado correctamente:"
    php -v | head -n 1
else
    echo -e "${ROJO}[ FAIL ] ${RESET}No se detectó el binario de PHP tras la instalación."
    exit 1
fi

# Recargar Apache si está activo para que cargue libapache2-mod-php
if systemctl is-active --quiet apache2; then
    sudo systemctl reload apache2
    echo -e "${VERDE}[ OK ] ${RESET}Apache2 recargado con el módulo PHP."
fi

echo -e "${VERDE}[ OK ] ${RESET}php_install finalizado correctamente."
echo "[----- Fin de la Instalación de PHP y extensiones: $(date) -----]"

exit 0