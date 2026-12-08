@echo off
rem Programa las tareas de mantenimiento en el Programador de tareas de Windows.
rem Ejecutar una vez, desde una consola con permisos de administrador.
rem   22:00 todos los dias ....... respaldo de la base de datos
rem   cada 5 minutos ............. verificacion de salud de la aplicacion
setlocal
set RUTA=%~dp0
schtasks /create /tn "Telar MX - Respaldo BD" /tr "\"%RUTA%respaldo_bd.bat\"" /sc daily /st 22:00 /f
schtasks /create /tn "Telar MX - Verificar salud" /tr "\"%RUTA%verificar_salud.bat\"" /sc minute /mo 5 /f
echo.
echo Tareas creadas. Revisar con:  schtasks /query /tn "Telar MX - Respaldo BD"
exit /b 0
