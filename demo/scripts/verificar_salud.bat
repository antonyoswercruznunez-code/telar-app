@echo off
rem Consulta /actuator/health y registra el resultado en logs\salud.log (codigo de salida 1 si no esta UP).
rem Variable opcional: SALUD_URL (por defecto http://localhost:8080/actuator/health)
setlocal
if "%SALUD_URL%"=="" set SALUD_URL=http://localhost:8080/actuator/health
set LOGDIR=%~dp0..\logs
if not exist "%LOGDIR%" mkdir "%LOGDIR%"
set TMPJSON=%TEMP%\telar_salud.json
set TMPHTTP=%TEMP%\telar_http.txt

curl -s -o "%TMPJSON%" -w "%%{http_code}" --max-time 10 "%SALUD_URL%" > "%TMPHTTP%" 2>nul
set CODIGO=000
set /p CODIGO=<"%TMPHTTP%"
findstr /c:"\"status\":\"UP\"" "%TMPJSON%" >nul 2>&1
set ESTADO=%errorlevel%

if "%CODIGO%"=="200" if "%ESTADO%"=="0" (
    echo %date% %time% OK salud=UP http=%CODIGO%>> "%LOGDIR%\salud.log"
    exit /b 0
)
echo %date% %time% FALLO salud!=UP http=%CODIGO% url=%SALUD_URL%>> "%LOGDIR%\salud.log"
echo FALLO: la aplicacion no responde UP (http=%CODIGO%)
exit /b 1
