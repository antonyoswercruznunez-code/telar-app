# Plan de mantenimiento — Telar MX

Garantiza la continuidad operativa y la recuperación del sistema. Todo está automatizado con **cron** y **scripts** en `demo/scripts/`.

## 1. Tareas programadas (cron)
Se instalan de una vez con:
```bash
cd demo && ./scripts/instalar_cron.sh      # revisar con: crontab -l
```
| Frecuencia | Tarea | Script | Resultado |
|---|---|---|---|
| Diario 02:00 | Respaldo completo de la base | `respaldo_bd.sh` | `respaldos/telar_mx_AAAAMMDD_HHMM.sql.gz` (se conservan 30 días) |
| Cada 5 min | Verificación de salud | `verificar_salud.sh` | línea en `logs/salud.log` |
| Domingo 03:30 | Depuración de logs | `limpiar_logs.sh` | comprime >7 días, borra comprimidos >60 días |
| Día 1 de cada mes, 04:00 | Prueba de restauración | `probar_restauracion.sh` | confirma que el último respaldo se puede restaurar |

Salida de todas las tareas: `logs/mantenimiento.log`. En Windows: `scripts\programar_tareas_windows.bat` (Programador de tareas) para respaldo y verificación de salud.

## 2. Respaldos
- Contenido: toda la base `telar_mx` (tablas, rutinas) con `--single-transaction` (sin bloquear la aplicación).
- Seguridad: el respaldo se crea con permisos `600`, la clave sale de variables de entorno, y `respaldos/` está en `.gitignore` (contiene datos de clientes).
- Un respaldo vacío o fallido se descarta y la tarea termina con error visible en `mantenimiento.log`.
- Recomendación: copiar `respaldos/` periódicamente a otro equipo o a la nube (regla 3-2-1).

## 3. Restauración
```bash
./scripts/restaurar_bd.sh respaldos/telar_mx_AAAAMMDD_HHMM.sql.gz     # pide confirmación (escribir SI)
```
Pasos ante una pérdida de datos: (1) detener la aplicación `sudo systemctl stop telar-app`; (2) restaurar el último respaldo bueno; (3) iniciar `sudo systemctl start telar-app`; (4) comprobar `/actuator/health` y revisar algunos registros.
Windows: `scripts\restaurar_bd.bat respaldos\telar_mx_AAAAMMDD_HHMM.sql`.

## 4. Actualizaciones de la aplicación
Procedimiento en `PLAN_DESPLIEGUE.md` (`desplegar.sh` con rollback automático). Antes de cambios en la base, ejecutar `respaldo_bd.sh` y aplicar las migraciones de `db/` en orden.

## 5. Mantenimiento preventivo
| Cuándo | Qué |
|---|---|
| Semanal | Revisar `telar-app-errores.log` y `salud.log`; verificar que existan respaldos recientes |
| Mensual | Leer el resultado de `probar_restauracion.sh`; revisar espacio en disco |
| Cada versión | `mvnw verify` (pruebas), reporte OWASP Dependency-Check (`-Pseguridad`) y actualizar librerías con vulnerabilidades |
| Trimestral | Cambiar claves de la base y de los usuarios administradores; revisar usuarios activos |

## 6. Responsables
Un integrante responsable del mantenimiento del servidor y otro de respaldo (suplente). Se registran incidencias y acciones en el informe de seguimiento.

## 7. Evidencias para la sustentación
- `crontab -l` con las 4 tareas.
- Contenido de `respaldos/` y una línea de `mantenimiento.log` con "Respaldo creado" y "se restaura bien".
