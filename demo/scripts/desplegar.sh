#!/usr/bin/env bash
# Despliegue en un servidor Linux con systemd: compila y prueba con Maven, instala el JAR,
# reinicia el servicio y comprueba /actuator/health. Si la nueva versión no queda UP, vuelve a la anterior.
# Uso (desde demo/):  ./scripts/desplegar.sh
set -euo pipefail

DEMO="$(cd "$(dirname "$0")/.." && pwd)"
DESTINO="${DESTINO:-/opt/telar-app}"
SERVICIO="${SERVICIO:-telar-app}"
URL="${SALUD_URL:-http://localhost:${PORT:-8080}/actuator/health}"
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

echo "1/5 Pruebas y empaquetado con Maven"
cd "$DEMO"
bash mvnw --batch-mode --no-transfer-progress clean verify

echo "2/5 Copia de seguridad del JAR actual"
$SUDO install -d "$DESTINO"
if [ -f "$DESTINO/telar-app.jar" ]; then $SUDO cp "$DESTINO/telar-app.jar" "$DESTINO/telar-app.jar.anterior"; fi

echo "3/5 Instalación del nuevo JAR en $DESTINO"
$SUDO install -m 0644 target/telar-app.jar "$DESTINO/telar-app.jar"

echo "4/5 Reinicio del servicio $SERVICIO"
$SUDO systemctl restart "$SERVICIO"

echo "5/5 Verificación de salud (hasta 90 s)"
for _ in $(seq 1 30); do
    if curl -s --max-time 5 "$URL" | grep -q '"status":"UP"'; then
        echo "Despliegue correcto: la aplicación responde UP."
        exit 0
    fi
    sleep 3
done

echo "ERROR: la aplicación no quedó UP. Se restaura la versión anterior." >&2
if [ -f "$DESTINO/telar-app.jar.anterior" ]; then
    $SUDO cp "$DESTINO/telar-app.jar.anterior" "$DESTINO/telar-app.jar"
    $SUDO systemctl restart "$SERVICIO"
fi
exit 1
