@echo off
:: ============================================================
::  G HUB Neustart
::  Behebt G HUB nach dem Aufwachen aus dem Ruhezustand.
::
::  - Per Doppelklick: UAC-Abfrage -> "Ja" bestaetigen.
::  - Per geplanter Aufgabe: laeuft automatisch, ohne UAC.
:: ============================================================

:: --- Adminrechte pruefen / anfordern ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

title G HUB Neustart
echo ============================================
echo   G HUB wird neu gestartet...
echo ============================================
echo.

echo [1/5] Beende alle G HUB Prozesse...
taskkill /F /IM lghub.exe              >nul 2>&1
taskkill /F /IM lghub_agent.exe        >nul 2>&1
taskkill /F /IM lghub_system_tray.exe  >nul 2>&1
taskkill /F /IM lghub_updater.exe      >nul 2>&1
taskkill /F /IM lghub_gl.exe           >nul 2>&1
timeout /t 2 /nobreak >nul

echo [2/5] Starte den LGHUB Updater Dienst neu...
net stop LGHUBUpdaterService >nul 2>&1
timeout /t 2 /nobreak >nul
net start LGHUBUpdaterService >nul 2>&1

echo [3/5] Starte den Hintergrund-Agent...
start "" "C:\Program Files\LGHUB\lghub_agent.exe"

echo [4/5] Warte, bis der Agent bereit ist (Port 9010)...
set "ready="
for /l %%i in (1,1,20) do (
    if not defined ready (
        powershell -NoProfile -Command "if(Get-NetTCPConnection -LocalPort 9010 -State Listen -ErrorAction SilentlyContinue){exit 0}else{exit 1}"
        if not errorlevel 1 set "ready=1"
        if not defined ready timeout /t 1 /nobreak >nul
    )
)

echo [5/5] Starte die G HUB Oberflaeche...
start "" "C:\Program Files\LGHUB\lghub.exe"

echo.
echo ============================================
echo   Fertig! G HUB ist wieder da.
echo ============================================
timeout /t 3 /nobreak >nul
exit /b
