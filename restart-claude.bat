@echo off
REM 12-Skills Pro - Restart Claude Code
REM Fuerza cierre de todos los procesos Claude y reabre la app.
REM Doble click para ejecutar.

echo.
echo ===============================================
echo  12-Skills Pro - Reiniciando Claude Code...
echo ===============================================
echo.

echo [1/3] Cerrando procesos Claude...
taskkill /F /IM "Claude.exe" /T 2>nul
taskkill /F /IM "claude.exe" /T 2>nul
taskkill /F /IM "Claude Code.exe" /T 2>nul

REM Esperar 2 segundos para que se libere el lock
echo [2/3] Esperando liberacion de recursos...
timeout /t 2 /nobreak >nul

echo [3/3] Abriendo Claude Code de nuevo...

REM Intenta abrir desde rutas tipicas
if exist "%LOCALAPPDATA%\Programs\claude\Claude.exe" (
    start "" "%LOCALAPPDATA%\Programs\claude\Claude.exe"
    goto :done
)
if exist "%LOCALAPPDATA%\AnthropicClaude\Claude.exe" (
    start "" "%LOCALAPPDATA%\AnthropicClaude\Claude.exe"
    goto :done
)
if exist "%ProgramFiles%\Claude\Claude.exe" (
    start "" "%ProgramFiles%\Claude\Claude.exe"
    goto :done
)

REM Fallback: abrir desde el menu inicio
start "" "shell:AppsFolder\Anthropic.Claude_*"

:done
echo.
echo ===============================================
echo  Claude Code reiniciado.
echo  Abre una conversacion NUEVA y prueba:
echo.
echo   /plugin marketplace
echo   /mvp
echo   /landing
echo.
echo  Tras 3 segundos esta ventana se cerrara.
echo ===============================================
echo.
timeout /t 3 /nobreak >nul
exit
