# Informe de pruebas de seguridad — Telar MX

> Este informe tiene dos partes: lo que **ya está automatizado en el código** y lo que se debe **ejecutar y pegar aquí** (escaneos con herramientas). Las secciones marcadas **[COMPLETAR]** requieren correr la herramienta y adjuntar su resultado real; no se deben llenar con datos inventados.

## 1. Alcance y entorno
Aplicación Telar MX (Spring Boot + Thymeleaf + MySQL). Versión probada: **[COMPLETAR: commit o tag]**. Fecha: **[COMPLETAR]**. Entorno: **[COMPLETAR: local / servidor]**.

## 2. Pruebas automatizadas de seguridad (JUnit, se ejecutan con `mvnw verify`)
| Clase de prueba | Qué comprueba |
|---|---|
| `SeguridadWebTest` | Anónimo redirigido a `/login`; vendedor no accede a `/usuarios`; administrador sí; logout exige token CSRF; BCrypt no guarda la clave en texto plano |
| `RolTest` | Solo se aceptan los dos roles del SRS; se rechazan roles inventados o vacíos |
| `ActuatorSeguridadTest` | `/actuator/health` público; `/actuator/metrics` e `info` exigen sesión y rol ADMIN |
| `EventosAutenticacionTest` | Cuenta de inicios de sesión fallidos/correctos; el nombre de usuario se limpia (anti falsificación de logs) |
| `ContextoLogFilterTest` | Cada petición queda asociada a usuario/IP y el contexto se limpia al terminar |
| `ClienteValidadorTest`, `ProductoValidadorTest` | Validación de datos de entrada |

Resultado: ejecutar `cd demo && ./mvnw verify` y adjuntar el resumen `Tests run: N, Failures: 0, Errors: 0` → **[COMPLETAR: pegar salida]**. Los reportes quedan en `demo/target/surefire-reports/`.

## 3. Controles de seguridad implementados (revisión de código)
| Riesgo (OWASP Top 10) | Control en Telar MX | Evidencia |
|---|---|---|
| A01 Control de acceso roto | Reglas por URL y rol; actuator solo ADMIN | `SeguridadConfig`, `Permisos` |
| A02 Fallos criptográficos | Contraseñas con BCrypt; cookie `secure` configurable para HTTPS | `SeguridadConfig`, `application-prod.properties` |
| A03 Inyección | Consultas con parámetros `?` (JdbcTemplate); salida escapada en Thymeleaf | `*Repository` |
| A05 Configuración insegura | Perfil `prod` sin stacktraces al usuario; claves por variables de entorno; endpoints de monitoreo limitados | `application-prod.properties` |
| A06 Componentes vulnerables | Análisis OWASP Dependency-Check (sección 4) | `pom.xml` perfil `seguridad` |
| A07 Fallos de autenticación | Registro y conteo de intentos fallidos; sesión con tiempo límite de 30 min | `EventosAutenticacion`, perfil `prod` |
| A09 Registro y monitoreo insuficientes | Logs estructurados con usuario/IP, accesos denegados y errores 5xx | `ContextoLogFilter`, `logback-spring.xml` |
| CSRF | Activo en todos los formularios | `SeguridadWebTest.logoutSinCsrfSeRechaza` |

## 4. Análisis de dependencias — OWASP Dependency-Check
```bash
cd demo
./mvnw -Pseguridad verify -DnvdApiKey=TU_CLAVE_NVD      # la clave es gratuita en nvd.nist.gov; sin ella tarda mucho
# Informe: demo/target/dependency-check-report.html
```
Resultado **[COMPLETAR]**:

| Librería | Versión | CVE | Severidad (CVSS) | Acción |
|---|---|---|---|---|
| | | | | |

## 5. Escaneo dinámico — OWASP ZAP (baseline)
Con la aplicación en ejecución (`http://localhost:8080`):
```bash
docker run --rm -t -v "$(pwd)":/zap/wrk:rw ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py -t http://host.docker.internal:8080 -r reporte-zap.html
```
Resultado **[COMPLETAR]**: adjuntar `reporte-zap.html` y resumir alertas.

| Alerta ZAP | Riesgo | Observación | Acción tomada |
|---|---|---|---|
| | | | |

## 6. Observaciones levantadas y correcciones
Completar con los hallazgos reales de las secciones 4 y 5 (qué se encontró, quién lo corrigió, en qué commit/Pull Request, y evidencia del reescaneo).

| N.º | Hallazgo | Severidad | Corrección | Estado |
|---|---|---|---|---|
| 1 | **[COMPLETAR]** | | | |

## 7. Conclusión
**[COMPLETAR]** tras ejecutar los escaneos: nivel de riesgo residual y recomendaciones.
