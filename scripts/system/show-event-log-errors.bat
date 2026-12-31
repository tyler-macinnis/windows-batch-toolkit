@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows recent Error and Warning events from the System and Application logs.
:: Usage         : show-event-log-errors.bat [count]
::                 If no count is provided, defaults to 20 events per log.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Run as Administrator for full access.
:: ============================================================

set "COUNT=%~1"
if "%COUNT%"=="" set "COUNT=20"

echo ==================================================
echo Recent System Log Errors
echo ==================================================
echo.
:: Levels: 1 = Critical, 2 = Error, 3 = Warning.
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2, 3 } -MaxEvents $env:COUNT -ErrorAction SilentlyContinue | Format-List TimeCreated, ProviderName, LevelDisplayName, Message"

echo.
echo ==================================================
echo Recent Application Log Errors
echo ==================================================
echo.
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Level = 1, 2, 3 } -MaxEvents $env:COUNT -ErrorAction SilentlyContinue | Format-List TimeCreated, ProviderName, LevelDisplayName, Message"

echo.
pause
exit /b 0
