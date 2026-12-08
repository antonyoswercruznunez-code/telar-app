#!/usr/bin/env bash
# Restaura la base telar_mx desde un respaldo (.sql o .sql.gz). SOBRESCRIBE los datos actuales.
# Uso:  ./restaurar_bd.sh respaldos/telar_mx_AAAAMMDD_HHMM.sql.gz [--si]
set -euo pipefail

ENTORNO="${TELAR_ENV:-/etc/telar-app/telar-app.env}"
if [ -f "$ENTORNO" ]; then set -a; . "$ENTORNO"; set +a; fi

ARCHIVO="${1:-}"
[ -f "$ARCHIVO" ] || { echo "Uso: $0 <archivo de respaldo .sql | .sql.gz> [--si]" >&2; exit 2; }

DB_USER="${DB_USER:-root}"
DB_PORT="${DB_PORT:-3307}"
[ -n "${DB_PASSWORD:-}" ] && export MYSQL_PWD="$DB_PASSWORD"

if [ "${2:-}" != "--si" ]; then
    read -r -p "Esto reemplaza los datos actuales de telar_mx. Escriba SI para continuar: " RESP
    [ "$RESP" = "SI" ] || { echo "Cancelado."; exit 1; }
fi

MYSQL=(mysql -h 127.0.0.1 -P "$DB_PORT" -u "$DB_USER")
"${MYSQL[@]}" -e "CREATE DATABASE IF NOT EXISTS telar_mx DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
case "$ARCHIVO" in
    *.gz) gunzip -c "$ARCHIVO" | "${MYSQL[@]}" telar_mx ;;
    *)    "${MYSQL[@]}" telar_mx < "$ARCHIVO" ;;
esac
echo "$(date '+%F %T') Restauración completada desde: $ARCHIVO"
