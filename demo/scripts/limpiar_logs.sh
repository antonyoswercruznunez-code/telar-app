#!/usr/bin/env bash
# Mantenimiento de logs: comprime los de más de 7 días y borra los comprimidos de más de 60.
# (Logback ya rota cada día; este script evita que la carpeta de logs crezca sin control.)
set -euo pipefail

ENTORNO="${TELAR_ENV:-/etc/telar-app/telar-app.env}"
if [ -f "$ENTORNO" ]; then set -a; . "$ENTORNO"; set +a; fi

LOG_DIR="${LOG_DIR:-$(dirname "$0")/../logs}"
DIAS_COMPRIMIR="${DIAS_COMPRIMIR:-7}"
DIAS_BORRAR="${DIAS_BORRAR:-60}"
[ -d "$LOG_DIR" ] || { echo "No existe $LOG_DIR"; exit 0; }

# Solo los archivos ya rotados (llevan fecha en el nombre); los que se están escribiendo no se tocan
find "$LOG_DIR" -type f -name 'telar-app*.20[0-9][0-9]-[0-9][0-9]-[0-9][0-9].log' -mtime +"$DIAS_COMPRIMIR" -exec gzip -f {} \;
find "$LOG_DIR" -type f -name '*.gz' -mtime +"$DIAS_BORRAR" -delete
echo "$(date '+%F %T') Logs depurados en $LOG_DIR (comprimir >${DIAS_COMPRIMIR}d, borrar >${DIAS_BORRAR}d)"
