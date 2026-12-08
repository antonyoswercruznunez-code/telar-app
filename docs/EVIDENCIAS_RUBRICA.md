> Actualización de arquitectura: ver `ARQUITECTURA_INICIAL.md`. Inventario ahora separa controlador, servicio, contrato DAO e implementación JDBC. Se añaden pruebas de comportamiento y de seguridad web, además de CI para GitHub. La cantidad de pruebas y las afirmaciones de esta rúbrica eran anteriores a esta mejora: usar el reporte actual de Maven. Tener pruebas no acredita TDD retrospectivo; otros servicios todavía contienen JDBC y la separación por DAO debe ampliarse progresivamente.
# Dónde está cada criterio de la rúbrica

Rutas relativas a `demo/src/main/java/com/example/demo/` (código) y `demo/src/test/java/com/example/demo/` (pruebas).

## 1. Arquitectura inicial: MVC, TDD, DAO, SOLID y seguridad 

| Principio | Evidencia |
|---|---|
| **MVC** | Modelo: `ClienteForm`, `ProductoForm`, `HistorialCliente`, `ResumenDashboard`. Vista: `demo/src/main/resources/templates/` (Thymeleaf, una carpeta por módulo). Controlador: `ClienteController`, `ProductoController`, `SeguimientoController`, `ReporteController`, `DashboardController`, `UsuarioController`, `CrudController` |
| **DAO** | Una clase `*Repository` por módulo con todo el SQL (JdbcTemplate): `ClienteRepository`, `ProductoRepository`, `PedidoSeguimientoRepository`, `ReporteRepository`, `DashboardRepository`, `UsuarioRepository`. Los controllers nunca tocan SQL |
| **TDD** | 53 pruebas unitarias en 13 clases de `src/test` (JUnit 5 + Mockito). No necesitan base de datos. Ver `StockServiceTest`, `ClienteServiceTest`, `ProductoServiceTest`, `PedidoSeguimientoServiceTest`, `ReporteServiceTest`, `DashboardServiceTest` |
| **SOLID** | **S**: validar (`ClienteValidador`, `ProductoValidador`), consultar (`*Repository`), orquestar (`*Service`) y exportar (`ReporteExcelService`, `ReportePdfService`) están separados. **O**: `FormatoReporte` y `EstadoPedido` (enums) permiten añadir formatos o estados sin tocar los controllers. **D**: todo se inyecta por constructor (`DashboardService` recibe un `Clock`, por eso se prueba con fecha fija). **Una sola fuente de verdad**: `seguridad/Permisos.java` |
| **Seguridad** | Contraseñas con BCrypt (`SeguridadConfig`); 2 roles (`Rol`, `Permisos`) con bloqueo de URLs por rol; CSRF activo en todos los formularios; consultas con parámetros `?` (sin inyección SQL); clave de BD por variable de entorno (`application.properties`); salidas escapadas en Thymeleaf y `textContent` en el JS del dashboard; `.gitignore` excluye secretos y respaldos |

## 2. Librerías de apoyo 
| Librería | Dónde se usa | Para qué |
|---|---|---|
| **Apache POI** | `reportes/ReporteExcelService` | Exportar ventas, pedidos, stock e insumos a Excel (.xlsx) |
| **Google Guava** | `Preconditions` en `ReporteService`, `ReporteExcelService`, `ReportePdfService`, `PedidoSeguimientoService`, `StockService` | Validar argumentos con mensajes claros |
| **Apache Commons Lang** | `StringUtils` en `ClienteValidador`, `ProductoValidador`, `ProductoService`, `ReporteService`, `ReporteExcelService`, `FormatoReporte`, `MenuApp` | Validar y limpiar texto |
| **Logback (SLF4J)** | Configuración: `src/main/resources/logback-spring.xml` (consola + archivo diario en `logs/`). Uso: `ClienteService`, `ProductoService`, `StockService`, `PedidoSeguimientoService`, `ReporteService`, `ReporteController`, `UsuarioController` | Registrar quién hizo qué (sin contraseñas) |
| OpenPDF (extra) | `reportes/ReportePdfService` | Exportar reportes a PDF (RF-23) |

Seguridad de la información: los logs nunca incluyen contraseñas; `respaldos/` y `logs/` no se suben a Git.

## 3. Proyecto final: pruebas, despliegue, monitoreo y mantenimiento

| Criterio de la rúbrica | Evidencia en el repositorio |
|---|---|
| Pruebas de software | `demo/src/test/java/` (JUnit 5, Mockito, H2); `mvnw verify`; cobertura con `mvnw -Pcobertura verify` (JaCoCo) |
| Pruebas de seguridad | `SeguridadWebTest`, `ActuatorSeguridadTest`, `EventosAutenticacionTest`; análisis de dependencias `mvnw -Pseguridad verify`; informe en `INFORME_PRUEBAS_SEGURIDAD.md` |
| Despliegue (Maven + servidor) | `pom.xml` (JAR `telar-app.jar`), `application-prod.properties`, `demo/deploy/telar-app.service`, `demo/scripts/desplegar.sh`, `Dockerfile` y `docker-compose.yml`; plan en `PLAN_DESPLIEGUE.md` |
| Monitoreo | `logback-spring.xml` (logs estructurados con niveles), `monitoreo/ContextoLogFilter`, `monitoreo/EventosAutenticacion`, Actuator (`/actuator/health`, `/actuator/metrics`), `scripts/verificar_salud.*`; plan en `PLAN_MONITOREO.md` |
| Mantenimiento | `scripts/respaldo_bd.*`, `restaurar_bd.*`, `probar_restauracion.sh`, `limpiar_logs.sh`, `instalar_cron.sh` (cron) y `programar_tareas_windows.bat`; plan en `PLAN_MANTENIMIENTO.md` |
| Documentación de código | Javadoc: `cd demo && ./mvnw javadoc:javadoc` → `demo/target/site/apidocs/index.html` |
