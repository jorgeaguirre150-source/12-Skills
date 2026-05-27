@echo off
REM Abre la demo de 12-Skills Pro en tu navegador
REM Doble click para ejecutar.

echo.
echo ===============================================
echo   12-Skills Pro - Abriendo demo en navegador...
echo ===============================================
echo.

start "" "%~dp0DEMO.html"

echo Listo. Disfruta la demo.
echo.
timeout /t 2 /nobreak >nul
exit
