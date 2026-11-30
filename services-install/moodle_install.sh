#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

WEB_DIR="/var/www/moodle"
VHOST_CONF="/etc/apache2/sites-available/moodle.conf"

DB_NAME="db_moodle"
DB_USER="moodle"
DB_PASS="moodle-database"

MOODLEDATA_DIR="/var/www/moodledata"

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

echo "[----- Inicio de la Instalación de Moodle: $(date) -----]"

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${ROJO}[ FAIL ] ${RESET}Error: Este script debe ejecutarse como root (usa sudo)."
    exit 1
fi

echo -e "${VERDE}[ OK ] ${RESET}Permisos de root confirmados."

# Actualizar Paquetes
echo -e "${AMARILLO}[ IDE ] ${RESET}Actualizado Paquetes"
sudo apt update
sudo apt upgrade -y
echo -e "${VERDE}[ OK ] ${RESET}Paquetes Actualizados"

mkdir -p "$TEMP_DIR" "$MOODLEDATA_DIR"

# 1. Crear base de datos y usuario de forma automática
echo -e "${AMARILLO}[ IDE ] ${RESET}Creando base de datos y usuario para Moodle"
mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

echo -e "${VERDE}[ OK ] ${RESET}Base de datos '${DB_NAME}' y usuario '${DB_USER}' listos"

# 2. Ajustar php.ini para Moodle
echo -e "${AMARILLO}[ IDE ] ${RESET}Ajustando parámetros de PHP en php.ini"
PHP_VER=$(php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;' 2>/dev/null)
PHP_INI="/etc/php/${PHP_VER}/apache2/php.ini"

if [ -n "$PHP_VER" ] && [ -f "$PHP_INI" ]; then
    sed -i -E 's/^;?\s*memory_limit\s*=.*/memory_limit = 512M/' "$PHP_INI"
    sed -i -E 's/^;?\s*upload_max_filesize\s*=.*/upload_max_filesize = 50M/' "$PHP_INI"
    sed -i -E 's/^;?\s*post_max_size\s*=.*/post_max_size = 50M/' "$PHP_INI"
    sed -i -E 's/^;?\s*max_input_vars\s*=.*/max_input_vars = 5000/' "$PHP_INI"
    echo -e "${VERDE}[ OK ] ${RESET}Parámetros PHP configurados en ${PHP_INI}"
else
    echo -e "${AMARILLO}[ IDE ] ${RESET}No se encontró php.ini de Apache automáticamente; revísalo si la web pide ajustes."
fi

# 3. Descargar y descomprimir Moodle en la carpeta temporal
mkdir -p "$TEMP_DIR"
echo -e "${AMARILLO}[ IDE ] ${RESET}Descargando Moodle en ${TEMP_DIR}"

LATEST_VER=$(curl -fsSL "https://api.github.com/repos/moodle/moodle/tags" | grep -oE '"name":\s*"v[0-9]+\.[0-9]+(\.[0-9]+)?"' | sed -E 's/.*"v([0-9]+\.[0-9]+).*/\1/' | sort -V | tail -n 1)
LATEST_VER="${LATEST_VER:-5.3}"
BRANCH_CODE=$(echo "$LATEST_VER" | tr -d '.')

MOODLE_FILE=$(curl -fsSL "https://packaging.moodle.org/stable${BRANCH_CODE}/" | grep -oE 'moodle-[0-9.]+\.tgz' | sort -V | tail -n 1)
[ -z "$MOODLE_FILE" ] && MOODLE_FILE="moodle-${LATEST_VER}.tgz"

MOODLE_URL="https://packaging.moodle.org/stable${BRANCH_CODE}/${MOODLE_FILE}"
MOODLE_ARCHIVE="${TEMP_DIR}/${MOODLE_FILE}"

rm -f "${TEMP_DIR}"/moodle*.tgz "${TEMP_DIR}/moodle"
wget -q -O "$MOODLE_ARCHIVE" "$MOODLE_URL" && gzip -t "$MOODLE_ARCHIVE" || { echo -e "${ROJO}[ FAIL ] ${RESET}Descarga corrupta o fallida (${MOODLE_URL})."; exit 1; }
tar -zxf "$MOODLE_ARCHIVE" -C "$TEMP_DIR/" || { echo -e "${ROJO}[ FAIL ] ${RESET}Error al descomprimir."; exit 1; }

echo -e "${VERDE}[ OK ] ${RESET}Moodle (${MOODLE_FILE}) descargado y descomprimido en ${TEMP_DIR}/moodle"

# 4. Mover código a WEB_DIR y aplicar permisos (solo 755/644 en código; moodledata con www-data)
echo -e "${AMARILLO}[ IDE ] ${RESET}Ubicando archivos y configurando permisos"
mv "$TEMP_DIR/moodle" "$WEB_DIR"

chown -R www-data:www-data "$WEB_DIR" "$MOODLEDATA_DIR"
find "$WEB_DIR" -type d -exec chmod 755 {} \;
find "$WEB_DIR" -type f -exec chmod 644 {} \;
echo -e "${VERDE}[ OK ] ${RESET}Permisos y propiedad www-data aplicados"

# 5. Crear Virtual Host en Apache para moodle.autoinstall.local
echo -e "${AMARILLO}[ IDE ] ${RESET}Configurando Virtual Host de Apache para Moodle"

cat <<EOF > "$VHOST_CONF"
<VirtualHost *:80>
    ServerName moodle.autoinstall.local
    DocumentRoot ${WEB_DIR}

    <Directory ${WEB_DIR}>
        Require all granted
        AllowOverride All
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/moodle_error.log
    CustomLog \${APACHE_LOG_DIR}/moodle_access.log combined
</VirtualHost>
EOF

sudo a2ensite moodle.conf
sudo systemctl restart apache2

echo -e "${VERDE}[ OK ] ${RESET}moodle_install finalizado correctamente."
echo "[----- Fin de la Instalación de Moodle: $(date) -----]"
exit 0