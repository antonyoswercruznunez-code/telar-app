# Plan de monitoreo — Telar MX

Objetivo: saber en todo momento **si la aplicación está viva (salud), cómo se comporta (rendimiento) y qué ocurre dentro (logs)**, y reaccionar antes de que el usuario lo note.

## 1. Logs (Logback)
- Configuración: `src/main/resources/logback-spring.xml`.
- **Formato estructurado clave=valor**, una línea por evento:
  `ts=2026-12-06T10:15:02.123-05:00 nivel=WARN  app=telar-app usuario=maria ip=10.0.0.7 req=a1b2c3d4 hilo=http-nio-8080-exec-3 logger=c.e.d.m.ContextoLogFilter msg="acceso_denegado metodo=GET ruta=/usuarios/lista estado=403 ms=4"`
- `usuario`, `ip` y `req` (identificador de petición) los agrega `ContextoLogFilter`, para seguir una operación de principio a fin.
- **Niveles**:

| Nivel | Cuándo se usa | Ejemplo |
|---|---|---|
| ERROR | Fallo que requiere atención (respuestas 5xx, excepciones) | `peticion_fallida ... estado=500` |
| WARN | Algo anormal que puede ser un ataque o un problema | `login_fallido`, `acceso_denegado`, `peticion_lenta` (>1,5 s) |
| INFO | Operaciones de negocio | `login_exitoso`, registros de clientes, ventas, stock |
| DEBUG | Detalle de cada petición (apagado por defecto) | `peticion metodo=GET ruta=/clientes` |

- Archivos (`LOG_DIR`, por defecto `logs/`; en servidor `/var/log/telar-app`): `telar-app.log` (diario, 30 días) y `telar-app-errores.log` (solo ERROR, 90 días).
- **Nunca** se registran contraseñas ni el contenido de formularios. Los nombres de usuario se limpian de saltos de línea para evitar falsificación de logs.
- Consultas útiles:
```bash
grep 'nivel=ERROR' /var/log/telar-app/telar-app.log
grep 'login_fallido' /var/log/telar-app/telar-app.log | tail
grep 'req=a1b2c3d4' /var/log/telar-app/telar-app.log
```

## 2. Herramienta de salud y rendimiento: Spring Boot Actuator
| Endpoint | Quién | Qué muestra |
|---|---|---|
| `/actuator/health` | Público (solo `UP`/`DOWN`) | Estado de la aplicación; con ADMIN, además la conexión a la base de datos y el disco |
| `/actuator/metrics` | ADMIN | Lista de métricas disponibles |
| `/actuator/metrics/{nombre}` | ADMIN | Valor de una métrica, p. ej. `jvm.memory.used` |
| `/actuator/info` | ADMIN | Versión y fecha de compilación |

Ejemplos:
```bash
curl http://localhost:8080/actuator/health
# con sesión de administrador (navegador):
#   /actuator/metrics/http.server.requests
#   /actuator/metrics/jvm.memory.used
#   /actuator/metrics/telar.login.fallidos
```
Seguridad: la regla está en `SeguridadConfig` y la comprueba `ActuatorSeguridadTest`.

## 3. Métricas clave
| Métrica | Fuente | Por qué importa | Umbral de alerta |
|---|---|---|---|
| Estado de salud | `/actuator/health` | La aplicación o la BD están caídas | `DOWN` en 1 verificación |
| Tiempo de respuesta | `http.server.requests` (promedio y máximo) | Experiencia del vendedor al registrar ventas | promedio > 1 s; peticiones > 1,5 s se registran como `peticion_lenta` |
| Peticiones con error 5xx | `http.server.requests` y logs ERROR | Fallos del sistema | > 0 en 5 min |
| Memoria usada | `jvm.memory.used` | Riesgo de caída por memoria | > 80 % del máximo (`-Xmx512m`) |
| CPU del proceso | `process.cpu.usage` | Saturación | > 80 % sostenido |
| Hilos activos | `jvm.threads.live` | Bloqueos | crecimiento continuo |
| Inicios de sesión fallidos | `telar.login.fallidos` | Intento de acceso indebido | > 5 en 5 min desde la misma IP |
| Inicios de sesión correctos | `telar.login.exitosos` | Uso normal del sistema | referencia |
| Espacio en disco de logs y respaldos | `health` (diskSpace) / `df -h` | Se llena y deja de respaldar | < 15 % libre |

## 4. Verificación automática
- `scripts/verificar_salud.sh` (Linux) / `verificar_salud.bat` (Windows) consulta `/actuator/health` **cada 5 minutos** (cron o Programador de tareas) y escribe el resultado en `logs/salud.log`. Con `--reiniciar` reinicia el servicio si no responde.
- Docker: `HEALTHCHECK` equivalente en el `Dockerfile`.

## 5. Respuesta ante alertas
| Alerta | Primera acción | Si persiste |
|---|---|---|
| `salud!=UP` | `systemctl status telar-app`, revisar `telar-app-errores.log` | Reiniciar servicio; si es la BD, revisar MySQL; si fue tras un despliegue, rollback |
| Muchos `login_fallido` | Identificar la IP en el log | Bloquear la IP en el firewall; cambiar claves afectadas |
| `peticion_lenta` frecuente | Ver cuál ruta (`ruta=`) | Revisar consultas SQL e índices del módulo |
| Memoria > 80 % | Ver `jvm.memory.used` | Aumentar `-Xmx` en el servicio o revisar fugas |

## 6. Responsables y revisión
Un integrante revisa `logs/salud.log` y `telar-app-errores.log` cada semana y deja constancia del resultado en el informe de seguimiento.
