# Telar MX

Aplicación Spring Boot, Thymeleaf y MySQL. Arquitectura organizada por módulos de negocio.

## Ejecutar

Requisitos: JDK 25 y MySQL. Importar `demo/src/main/resources/db/telar_mx.sql` y revisar las migraciones de `db/` antes de aplicarlas a una base existente. Los datos de demostración no deben utilizarse en producción.

Configurar `DB_URL`, `DB_USER` y `DB_PASSWORD` en el entorno con una cuenta de MySQL de privilegios mínimos. Los valores actuales por defecto son para desarrollo local.

Desde `demo/`:

```powershell
.\mvnw.cmd test
.\mvnw.cmd spring-boot:run
```

En Linux/macOS usar `bash mvnw` en lugar de `mvnw.cmd`.

## Arquitectura y evidencias

Ver [arquitectura](docs/ARQUITECTURA_INICIAL.md), [evidencias](docs/EVIDENCIAS_RUBRICA.md) y [requerimientos](docs/TRAZABILIDAD_RF.md).

La referencia de separación por capas es inventario:

`InventarioController → InventarioService → InventarioDao ← InventarioJdbcDao → MySQL`

La vista continúa en `templates/catalogo/inventario.html`.

## Despliegue, monitoreo y mantenimiento

- **Empaquetar:** `.\mvnw.cmd clean verify` genera `demo/target/telar-app.jar`. Ejecutar en producción con `--spring.profiles.active=prod` y las variables `DB_URL`, `DB_USER`, `DB_PASSWORD`.
- **Servidor Linux:** ver [plan de despliegue](docs/PLAN_DESPLIEGUE.md) (`scripts/desplegar.sh`, servicio systemd en `demo/deploy/`). **Docker:** `docker compose up -d --build` desde `demo/`.
- **Monitoreo:** logs estructurados en `logs/`, salud en `/actuator/health`, métricas en `/actuator/metrics` (solo administrador). Ver [plan de monitoreo](docs/PLAN_MONITOREO.md).
- **Mantenimiento:** respaldos, cron y restauración en [plan de mantenimiento](docs/PLAN_MANTENIMIENTO.md); instalar tareas con `scripts/instalar_cron.sh`.
- **Seguridad:** `.\mvnw.cmd -Pseguridad verify` (OWASP Dependency-Check) y [informe de pruebas de seguridad](docs/INFORME_PRUEBAS_SEGURIDAD.md). Cobertura: `.\mvnw.cmd -Pcobertura verify`.

## GitHub

Trabajar en ramas `feature/...`, ejecutar las pruebas y abrir un Pull Request a `main`. El workflow `.github/workflows/verificar.yml` ejecuta `verify` con Java 25 en cada Pull Request y en pushes a `main` o `feature/**`. La protección de ramas debe configurarse en GitHub para exigir el check antes de fusionar.

No subir contraseñas, archivos `.env`, respaldos ni logs. No se debe afirmar que todo el proyecto se desarrolló con TDD únicamente porque existen pruebas.
