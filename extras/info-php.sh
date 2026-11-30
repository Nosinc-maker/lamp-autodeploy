#!/bin/bash

LOG_FILE="./logs.log"
TEMP_DIR="./tmp-folder"

TARGET_FILE="/var/www/html/info.php"

# Redirigir toda la salida a pantalla y al archivo de log simultáneamente
exec > >(tee -a "$LOG_FILE") 2>&1

# Definir códigos de colores ANSI
VERDE="\033[0;32m"
ROJO="\033[0;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"   # Importante para restablecer el color por defecto

echo "creando init.php en"
cat <<'EOF' > "$TARGET_FILE"
<?php
phpinfo();
EOF

# Permisos
chown www-data:www-data "$TARGET_FILE"
chmod 644 "$TARGET_FILE"

echo "Archivo creado en $TARGET_FILE"
exit 0