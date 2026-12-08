#!/usr/bin/env bash
# Respaldo de la base telar_mx (RNF-10). Variables opcionales: DB_USER, DB_PASSWORD, DB_PORT
# En el servidor se leen de /etc/telar-app/telar-app.env (o de la ruta indicada en TELAR_ENV).
# Genera respaldos/telar_mx_AAAAMMDD_HHMM.sql.gz y conserva los de los últimos 30 días.
set -euo pipefail

ENTORNO="${TELAR_ENV:-/etc/telar-app/telar-app.env}"
if [ -f "$ENTORNO" ]; then set -a; . "$ENTORNO"; set +a; fi

DB_USER="${DB_USER:-root}"
DB_PORT="${DB_PORT:-3307}"
[ -n "${DB_PASSWORD:-}" ] && export MYSQL_PWD="$DB_PASSWORD"

DESTINO="$(dirname "$0")/../respaldos"
mkdir -p "$DESTINO"
ARCHIVO="$DESTINO/telar_mx_$(date +%Y%m%d_%H%M).sql.gz"

if ! mysqldump -h 127.0.0.1 -P "$DB_PORT" -u "$DB_USER" --routines --single-transaction telar_mx | gzip > "$ARCHIVO"; then
    echo "$(date '+%F %T') ERROR: no se pudo crear el respaldo" >&2
    rm -f "$ARCHIVO"
    exit 1
fi
# Un respaldo vacío no sirve: se descarta y se avisa
if [ ! -s "$ARCHIVO" ] || [ "$(stat -c %s "$ARCHIVO")" -lt 200 ]; then
    echo "$(date '+%F %T') ERROR: el respaldo salió vacío" >&2
    rm -f "$ARCHIVO"
    exit 1
fi
chmod 600 "$ARCHIVO"
echo "$(date '+%F %T') Respaldo creado: $ARCHIVO"

# Se conservan solo los respaldos de los últimos 30 días
find "$DESTINO" -name 'telar_mx_*.sql*' -mtime +30 -delete
