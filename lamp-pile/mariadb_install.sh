#!/bin/bash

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

echo -e "${VERDE}[ OK ] ${RESET}mariadb_install finalizado correctamente."
echo "[----- Fin de la Instalación de MariaDB: $(date) -----]"

exit 0ç
...