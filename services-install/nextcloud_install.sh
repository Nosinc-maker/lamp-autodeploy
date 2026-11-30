#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

WEB_DIR="/var/www/nextcloud"
VHOST_CONF="/etc/apache2/sites-available/nextcloud.conf"

DB_NAME="db_nextcloud"
DB_USER="nextcloud"
DB_PASS="nexcloud-database"

echo "[----- Inicio de la Instalación de Nextcloud: $(date) -----]"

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

# Actualizar Paquetes
echo -e "${AMARILLO}[ IDE ] ${RESET}Actualizado Paquetes"
sudo apt update
sudo apt upgrade -y
echo -e "${VERDE}[ OK ] ${RESET}Paquetes Actualizados"

mkdir -p "$TEMP_DIR"

# 1. Crear base de datos y usuario de forma automática
echo -e "${AMARILLO}[ IDE ] ${RESET}Creando base de datos y usuario para Nextcloud"
mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

echo -e "${VERDE}[ OK ] ${RESET}Base de datos '${DB_NAME}' y usuario '${DB_USER}' listos"

# 2. Descargar y descomprimir en la carpeta temporal
echo -e "${AMARILLO}[ IDE ] ${RESET}Descargando Nextcloud en ${TEMP_DIR}"
wget -q -O "$TEMP_DIR/latest.zip" "https://download.nextcloud.com/server/releases/latest.zip"

unzip -q "$TEMP_DIR/latest.zip" -d "$TEMP_DIR/"
echo -e "${VERDE}[ OK ] ${RESET}Nextcloud descargado y descomprimido en ${TEMP_DIR}/nextcloud"

# 3. Mover a /var/www y ajustar propiedad y permisos (755 carpetas / 644 archivos)
echo -e "${AMARILLO}[ IDE ] ${RESET}Ubicando archivos en ${WEB_DIR} y aplicando permisos"
mv "$TEMP_DIR/nextcloud" "$WEB_DIR"

# Permisos www-data
chown -R www-data:www-data "$WEB_DIR"
find "$WEB_DIR" -type d -exec chmod 755 {} \;
find "$WEB_DIR" -type f -exec chmod 644 {} \;
echo -e "${VERDE}[ OK ] ${RESET}Permisos y propiedad www-data aplicados"

# 4. Crear Virtual Host en Apache para nextcloud.autoinstall.local
echo -e "${AMARILLO}[ IDE ] ${RESET}Configurando Virtual Host de Apache para Nextcloud"

cat <<EOF > "$VHOST_CONF"
<VirtualHost *:80>
    ServerName nextcloud.autoinstall.local
    DocumentRoot ${WEB_DIR}

    <Directory ${WEB_DIR}>
        Require all granted
        AllowOverride All
        Options FollowSymLinks MultiViews
        <IfModule mod_dav.c>
            Dav off
        </IfModule>
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/nextcloud_error.log
    CustomLog \${APACHE_LOG_DIR}/nextcloud_access.log combined
</VirtualHost>
EOF

sudo a2ensite nextcloud.conf
sudo a2enmod rewrite headers env dir mime

systemctl restart apache2
echo -e "${VERDE}[ OK ] ${RESET}Sitio habilitado y Apache2 reiniciado correctamente"

echo -e "${VERDE}[ OK ] ${RESET}nextcloud_install finalizado correctamente."
echo "[----- Fin de la Instalación de Nextcloud: $(date) -----]"
exit 0