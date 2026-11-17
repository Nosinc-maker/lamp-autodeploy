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
echo -e "${VERDE}[ OK ]${RESET} Directorio temporal creado en: $TEMP_DIR"

# Busqueda de los archivos instaladores a traves de sus rutas y comprobar si estan
SCRIPTS_REQUERIDOS=(
    "./lamp-pile/Base-Install.sh"
    "./lamp-pile/apache_install.sh"
    "./lamp-pile/mariadb_install.sh"
    "./lamp-pile/php_install.sh"
    "./services-install/nextcloud_install.sh"
    "./services-install/wordpress_install.sh"
    "./services-install/moodle_install.sh"
)

for script in "${SCRIPTS_REQUERIDOS[@]}"; do
    # Comprobar si el archivo existe físicamente en su directorio
    if [ -f "$script" ]; then
        echo -e "${AMARILLO}[ Warning ] Procesando:${RESET} $(basename "$script")"
        chmod +x "$script"
        
        # Ejecutar pasando la ruta del directorio temporal como argumento
        if bash "$script" "$TEMP_DIR"; then
            echo -e "    ${VERDE}[ OK ]${RESET} Módulo completado con éxito."
        else
            echo -e "    ${ROJO}[ FAIL ]${RESET} Error crítico en $(basename "$script"). Abortando despliegue."
            exit 1
        fi
    else
        # Si falta alguno, se detiene inmediatamente por seguridad
        echo -e "${ROJO}[ FAIL ]${RESET} Error crítico: No se encuentra el archivo obligatorio '$script'."
        echo -e "${ROJO}[ ABORT ]${RESET} El despliegue se detiene por seguridad."
        exit 1
    fi
    echo "--------------------------------------------------"
done

echo -e "${VERDE}[ OK ]${RESET} Despliegue completado sin errores aparentes"
echo "=========================================="
