# Respaldo y restauración de la base de datos (RNF-10)

Plan completo de mantenimiento: ver `PLAN_MANTENIMIENTO.md`.

## Hacer un respaldo
Con MySQL encendido, desde `demo/`:

    scripts\respaldo_bd.bat          (Windows, XAMPP: genera .sql)
    ./scripts/respaldo_bd.sh         (Linux / macOS: genera .sql.gz comprimido)

Se crea `demo/respaldos/telar_mx_AAAAMMDD_HHMM...` y se conservan los últimos 30 días.
La clave se toma de la variable de entorno `DB_PASSWORD` (o de `/etc/telar-app/telar-app.env` en el servidor); no se escribe en el script.

## Programarlo
- **Linux (cron):** `./scripts/instalar_cron.sh` instala respaldo diario 02:00, verificación de salud cada 5 min, depuración de logs semanal y prueba de restauración mensual. Revisar con `crontab -l`.
- **Windows:** `scripts\programar_tareas_windows.bat` (Programador de tareas: respaldo diario 22:00 y verificación de salud cada 5 min).

## Restaurar
    ./scripts/restaurar_bd.sh respaldos/telar_mx_AAAAMMDD_HHMM.sql.gz     (Linux, pide confirmación)
    scripts\restaurar_bd.bat respaldos\telar_mx_AAAAMMDD_HHMM.sql        (Windows)

## Comprobar que un respaldo sirve
    ./scripts/probar_restauracion.sh

Restaura el último respaldo en una base temporal (`telar_mx_prueba`), compara el número de tablas con la base real y la borra. No toca los datos reales.

La carpeta `respaldos/` está en `.gitignore`: los respaldos tienen datos de clientes y no deben subirse a GitHub.
