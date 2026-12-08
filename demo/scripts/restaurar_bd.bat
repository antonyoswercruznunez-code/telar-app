@echo off
rem Restaura la base telar_mx desde un respaldo .sql (SOBRESCRIBE los datos actuales).
rem Uso:  scripts\restaurar_bd.bat respaldos\telar_mx_AAAAMMDD_HHMM.sql
rem Variables opcionales: DB_USER (root), DB_PASSWORD (vacia), DB_PORT (3307), MYSQL (ruta de XAMPP)
setlocal
if "%~1"=="" (
    echo Uso: %~nx0 ruta\al\respaldo.sql
    exit /b 2
)
if not exist "%~1" (
    echo ERROR: no existe el archivo %~1
    exit /b 2
)
if "%DB_USER%"=="" set DB_USER=root
if "%DB_PORT%"=="" set DB_PORT=3307
if "%MYSQL%"=="" set MYSQL=C:\xampp\mysql\bin\mysql.exe
if not "%DB_PASSWORD%"=="" set MYSQL_PWD=%DB_PASSWORD%

set /p RESP=Esto reemplaza los datos actuales de telar_mx. Escriba SI para continuar: 
if /i not "%RESP%"=="SI" (
    echo Cancelado.
    exit /b 1
)
"%MYSQL%" -h 127.0.0.1 -P %DB_PORT% -u %DB_USER% -e "CREATE DATABASE IF NOT EXISTS telar_mx DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
"%MYSQL%" -h 127.0.0.1 -P %DB_PORT% -u %DB_USER% telar_mx < "%~1"
if errorlevel 1 (
    echo ERROR: la restauracion fallo.
    exit /b 1
)
echo Restauracion completada desde: %~1
exit /b 0
