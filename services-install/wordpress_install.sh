#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

WEB_DIR="/var/www/wordpress"
VHOST_CONF="/etc/apache2/sites-available/wordpress.conf"

DB_NAME="db_wordpress"
DB_USER="wordpress"
DB_PASS="wordpress-database"

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

# Ejemplos de uso
#echo -e "${VERDE}[+] ¡Operación realizada con éxito!${RESET}"
#echo -e "${ROJO}[-] Error: No se pudo completar la acción.${RESET}"

echo "[----- Inicio de la Instalación de WordPress: $(date) -----]"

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
echo -e "${AMARILLO}[ IDE ] ${RESET}Creando base de datos y usuario para Wordpress"
mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

echo -e "${VERDE}[ OK ] ${RESET}Base de datos '${DB_NAME}' y usuario '${DB_USER}' listos"


# 2. Descargar y descomprimir WordPress en la carpeta temporal
echo -e "${AMARILLO}[ IDE ] ${RESET}Descargando WordPress en ${TEMP_DIR}"
wget -q -O "$TEMP_DIR/latest-es_ES.tar.gz" "https://es.wordpress.org/latest-es_ES.tar.gz"
tar -zxf "$TEMP_DIR/latest-es_ES.tar.gz" -C "$TEMP_DIR/"
echo -e "${VERDE}[ OK ] ${RESET}WordPress descargado y descomprimido en ${TEMP_DIR}/wordpress"

# 3. Mover a WEB_DIR y aplicar permisos (755 carpetas / 644 archivos)
echo -e "${AMARILLO}[ IDE ] ${RESET}Ubicando archivos en ${WEB_DIR} y aplicando permisos"
mv "$TEMP_DIR/wordpress" "$WEB_DIR"

# Permisos www-data
chown -R www-data:www-data "$WEB_DIR"
find "$WEB_DIR" -type d -exec chmod 755 {} \;
find "$WEB_DIR" -type f -exec chmod 644 {} \;
echo -e "${VERDE}[ OK ] ${RESET}Permisos y propiedad www-data aplicados"

# 4. Crear Virtual Host en Apache para wordpress.autoinstall.local
echo -e "${AMARILLO}[ IDE ] ${RESET}Configurando Virtual Host de Apache para Wordpress"

cat <<EOF > "$VHOST_CONF"
<VirtualHost *:80>
    ServerName wordpress.autoinstall.local
    DocumentRoot ${WEB_DIR}

    <Directory ${WEB_DIR}>
        Require all granted
        AllowOverride All
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/wordpress_error.log
    CustomLog \${APACHE_LOG_DIR}/wordpress_access.log combined
</VirtualHost>
EOF

sudo a2ensite wordpress.conf
sudo a2dissite 000-default.conf
sudo a2enmod rewrite
sudo systemctl restart apache2
echo -e "${VERDE}[ OK ] ${RESET}Sitio habilitado y Apache2 reiniciado correctamente"

echo -e "${VERDE}[ OK ] ${RESET}wordpress_install finalizado correctamente."
echo "[----- Fin de la Instalación de WordPress: $(date) -----]"
exit 0