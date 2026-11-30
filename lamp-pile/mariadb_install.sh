#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

echo "[----- Inicio de la Instalación de MariaDB: $(date) -----]"

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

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

# Instalacion de MariaDB

echo -e "${AMARILLO}[ IDE ] ${RESET}Instalando Paquetes de MariaDB"
sudo apt install -y mariadb-server

echo -e "${VERDE}[ OK ] ${RESET}Paquetes de MariaDB Instalados"

# Asegurar que el servicio está iniciado antes del bastionado
sudo systemctl start mariadb

# Bastionado automático de MariaDB con las respuestas de tus capturas:
# Enter (sin contraseña actual), n (unix_socket), n (cambiar root password),
# y (usuarios anónimos), y (login remoto root), y (borrar test), y (recargar privilegios)
echo -e "${AMARILLO}[ IDE ] ${RESET}Ejecutando bastionado automático de MariaDB"
RESPUESTAS_BASTIONADO=$(printf "\nn\nn\ny\ny\ny\ny\n")

if command -v mariadb-secure-installation >/dev/null 2>&1; then
    printf "%s" "$RESPUESTAS_BASTIONADO" | sudo mariadb-secure-installation
elif command -v mysql_secure_installation >/dev/null 2>&1; then
    printf "%s" "$RESPUESTAS_BASTIONADO" | sudo mysql_secure_installation
else
    echo -e "${ROJO}[ FAIL ] ${RESET}No se encontró el comando de bastionado de MariaDB."
    exit 1
fi
echo -e "${VERDE}[ OK ] ${RESET}Bastionado de MariaDB completado"

# Comprobación de estado del servicio
if systemctl is-active --quiet mariadb; then
    echo -e "${VERDE}[ OK ] ${RESET}El servicio MariaDB está activo y corriendo."
    systemctl status mariadb --no-pager | grep -E "Loaded:|Active:|Main PID:"
else
    echo -e "${ROJO}[ FAIL ] ${RESET}El servicio MariaDB NO está activo."
    exit 1
fi

echo -e "${VERDE}[ OK ] ${RESET}mariadb_install finalizado correctamente."
echo "[----- Fin de la Instalación de MariaDB: $(date) -----]"

exit 0