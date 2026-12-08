#!/usr/bin/env bash
# Comprueba que el último respaldo SIRVE: lo restaura en una base temporal (telar_mx_prueba),
# compara el número de tablas con la base real y borra la temporal. No toca los datos reales.
set -euo pipefail

ENTORNO="${TELAR_ENV:-/etc/telar-app/telar-app.env}"
if [ -f "$ENTORNO" ]; then set -a; . "$ENTORNO"; set +a; fi

DB_USER="${DB_USER:-root}"
DB_PORT="${DB_PORT:-3307}"
[ -n "${DB_PASSWORD:-}" ] && export MYSQL_PWD="$DB_PASSWORD"

DESTINO="$(dirname "$0")/../respaldos"
ULTIMO="$(ls -1t "$DESTINO"/telar_mx_*.sql* 2>/dev/null | head -n 1 || true)"
[ -n "$ULTIMO" ] || { echo "$(date '+%F %T') ERROR: no hay respaldos en $DESTINO" >&2; exit 1; }

MYSQL=(mysql -h 127.0.0.1 -P "$DB_PORT" -u "$DB_USER" -N -B)
tablas() { "${MYSQL[@]}" -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$1'"; }

"${MYSQL[@]}" -e "DROP DATABASE IF EXISTS telar_mx_prueba; CREATE DATABASE telar_mx_prueba DEFAULT CHARACTER SET utf8mb4"
trap '"${MYSQL[@]}" -e "DROP DATABASE IF EXISTS telar_mx_prueba" >/dev/null 2>&1 || true' EXIT

case "$ULTIMO" in
    *.gz) gunzip -c "$ULTIMO" | "${MYSQL[@]}" telar_mx_prueba ;;
    *)    "${MYSQL[@]}" telar_mx_prueba < "$ULTIMO" ;;
esac

REAL="$(tablas telar_mx)"
PRUEBA="$(tablas telar_mx_prueba)"
if [ "$REAL" = "$PRUEBA" ] && [ "$PRUEBA" -gt 0 ]; then
    echo "$(date '+%F %T') OK: $(basename "$ULTIMO") se restaura bien ($PRUEBA tablas, igual que la base real)"
else
    echo "$(date '+%F %T') ERROR: $(basename "$ULTIMO") tiene $PRUEBA tablas y la base real $REAL" >&2
    exit 1
fi
