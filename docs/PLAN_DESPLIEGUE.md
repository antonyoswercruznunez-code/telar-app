# Plan de despliegue — Telar MX

Aplicación Java 25 (Spring Boot, Thymeleaf) empaquetada con **Maven** en un único JAR ejecutable (`target/telar-app.jar`) con Tomcat embebido, y MySQL como base de datos.

## 1. Entornos
| Entorno | Uso | Perfil de Spring | Base de datos |
|---|---|---|---|
| Desarrollo | PC del integrante (XAMPP, puerto 3307) | por defecto | `telar_mx` local, valores por defecto de `application.properties` |
| Producción | Servidor Linux (VM o VPS) | `prod` (`application-prod.properties`) | MySQL 8.x, usuario con privilegios mínimos |

## 2. Requisitos del servidor
- Linux (Ubuntu 22.04/24.04 o similar) con `systemd`.
- JDK 25 (por ejemplo Temurin) — `java -version`.
- MySQL 8.x o MariaDB; cliente `mysql`/`mysqldump` para los respaldos.
- `curl` (health check) y `cron`.
- Puerto 8080 abierto (o un proxy inverso con HTTPS delante).

## 3. Preparar el servidor (una sola vez)
```bash
# usuario del servicio y carpetas
sudo useradd --system --home /opt/telar-app --shell /usr/sbin/nologin telar
sudo mkdir -p /opt/telar-app /var/log/telar-app /etc/telar-app
sudo chown telar:telar /opt/telar-app /var/log/telar-app

# base de datos con un usuario de privilegios mínimos (solo sobre telar_mx)
sudo mysql < demo/src/main/resources/db/telar_mx.sql
sudo mysql -e "CREATE USER 'telar_app'@'localhost' IDENTIFIED BY 'CLAVE_SEGURA';
               GRANT SELECT, INSERT, UPDATE, DELETE ON telar_mx.* TO 'telar_app'@'localhost';"

# variables de entorno (clave fuera del repositorio)
sudo cp demo/deploy/telar-app.env.example /etc/telar-app/telar-app.env
sudo nano /etc/telar-app/telar-app.env        # completar DB_PASSWORD, etc.
sudo chmod 600 /etc/telar-app/telar-app.env && sudo chown telar /etc/telar-app/telar-app.env

# servicio systemd
sudo cp demo/deploy/telar-app.service /etc/systemd/system/
sudo systemctl daemon-reload && sudo systemctl enable telar-app
```
> Los respaldos con `mysqldump` necesitan un usuario con permiso de lectura (`SELECT, LOCK TABLES, SHOW VIEW, TRIGGER, EVENT, PROCESS` según el caso) — se puede usar otro usuario en `DB_USER` para los scripts.

## 4. Desplegar (cada versión nueva)
Desde `demo/` en el servidor, con el código ya descargado (`git pull`):
```bash
./scripts/desplegar.sh
```
El script: (1) ejecuta `mvnw clean verify` — **no despliega si fallan las pruebas**; (2) guarda el JAR actual como `telar-app.jar.anterior`; (3) instala el nuevo JAR en `/opt/telar-app`; (4) reinicia el servicio; (5) consulta `/actuator/health` hasta 90 s. **Si no queda `UP`, restaura automáticamente la versión anterior** (rollback).

Comprobación manual:
```bash
sudo systemctl status telar-app
curl http://localhost:8080/actuator/health        # {"status":"UP"}
sudo journalctl -u telar-app -n 50
```

## 5. Alternativa con Docker
```bash
cd demo
cp .env.example .env        # cambiar claves
docker compose up -d --build
```
Levanta MySQL (con el esquema y los datos de demostración la primera vez) y la aplicación, con `HEALTHCHECK` sobre `/actuator/health`.

## 6. Configuración por entorno (sin claves en el código)
`DB_URL`, `DB_USER`, `DB_PASSWORD`, `LOG_DIR`, `PORT`, `COOKIE_SEGURA`. En `prod` no existen valores por defecto de la base: si falta una variable, la aplicación no arranca.

## 7. Integración continua
`.github/workflows/verificar.yml` ejecuta `verify` con Java 25 en cada Pull Request y en pushes a `main` y `feature/**`, y publica el JAR y los reportes de pruebas como artefactos.

## 8. Reversa
`telar-app.jar.anterior` se restaura sola si el despliegue falla. Para volver manualmente: copiar ese archivo sobre `telar-app.jar` y `sudo systemctl restart telar-app`. Si el problema está en los datos: ver `PLAN_MANTENIMIENTO.md` (restauración).

## 9. Evidencias que conviene capturar para la sustentación
- Salida de `./scripts/desplegar.sh` (BUILD SUCCESS + "Despliegue correcto").
- `systemctl status telar-app` en `active (running)`.
- Navegador con la aplicación en el servidor y `/actuator/health` en `UP`.
