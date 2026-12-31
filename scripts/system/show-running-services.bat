@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists all currently running Windows services.
:: Usage         : Run directly. Pipe to a file to save output.
:: Requirements  : Windows CMD, sc
:: Notes         : Shows service name and display name.
:: ============================================================

echo ==================================================
echo Running Windows Services
echo ==================================================
echo.

:: No state= option: sc lists running services by default and rejects "state= running".
sc query type= all | findstr /R "SERVICE_NAME DISPLAY_NAME"

echo.
pause
exit /b 0
