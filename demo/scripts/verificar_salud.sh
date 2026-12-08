#!/usr/bin/env bash
# Consulta /actuator/health. Si la aplicación no responde UP lo registra en logs/salud.log y sale con código 1.
# Uso:  ./verificar_salud.sh [--reiniciar]     (con --reiniciar intenta reiniciar el servicio telar-app)
set -u

ENTORNO="${TELAR_ENV:-/etc/telar-app/telar-app.env}"
if [ -f "$ENTORNO" ]; then set -a; . "$ENTORNO"; set +a; fi

URL="${SALUD_URL:-http://localhost:${PORT:-8080}/actuator/health}"
LOG_DIR="${LOG_DIR:-$(dirname "$0")/../logs}"
mkdir -p "$LOG_DIR"
REGISTRO="$LOG_DIR/salud.log"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

CODIGO="$(curl -s -o "$TMP" -w '%{http_code}' --max-time 10 "$URL" || true)"
if [ "$CODIGO" = "200" ] && grep -q '"status":"UP"' "$TMP"; then
    echo "$(date '+%F %T') OK salud=UP http=$CODIGO" >> "$REGISTRO"
    # El registro no debe crecer sin límite: se conservan las últimas 2000 líneas
    if [ "$(wc -l < "$REGISTRO")" -gt 4000 ]; then tail -n 2000 "$REGISTRO" > "$REGISTRO.tmp" && mv "$REGISTRO.tmp" "$REGISTRO"; fi
    exit 0
fi

echo "$(date '+%F %T') FALLO salud!=UP http=${CODIGO:-sin-respuesta} url=$URL" | tee -a "$REGISTRO" >&2
if [ "${1:-}" = "--reiniciar" ]; then
    SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
    $SUDO systemctl restart "${SERVICIO:-telar-app}" \
        && echo "$(date '+%F %T') Servicio reiniciado" >> "$REGISTRO" \
        || echo "$(date '+%F %T') No se pudo reiniciar el servicio" >> "$REGISTRO"
fi
exit 1
