#!/usr/bin/env bash
# Instala (o actualiza) las tareas programadas de Telar MX en el crontab del usuario actual.
# Se puede ejecutar varias veces: reemplaza solo sus propias líneas (marcadas con "# telar-app").
#   02:00 todos los días ........ respaldo de la base de datos
#   cada 5 minutos .............. verificación de salud de la aplicación
#   03:30 domingos .............. depuración de logs
#   04:00 día 1 de cada mes ..... prueba de restauración del último respaldo
set -euo pipefail

RUTA="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="${LOG_DIR:-$RUTA/../logs}"
mkdir -p "$LOG_DIR"
chmod +x "$RUTA"/*.sh
MARCA="# telar-app"
SALIDA=">> $LOG_DIR/mantenimiento.log 2>&1"

( crontab -l 2>/dev/null | grep -v "$MARCA" || true
  echo "0 2 * * * $RUTA/respaldo_bd.sh $SALIDA $MARCA"
  echo "*/5 * * * * $RUTA/verificar_salud.sh $SALIDA $MARCA"
  echo "30 3 * * 0 $RUTA/limpiar_logs.sh $SALIDA $MARCA"
  echo "0 4 1 * * $RUTA/probar_restauracion.sh $SALIDA $MARCA"
) | crontab -

echo "Tareas instaladas. Revisar con:  crontab -l"
