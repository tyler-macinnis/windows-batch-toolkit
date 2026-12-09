@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Resets key Windows network components for troubleshooting.
:: Usage         : Run as administrator when resolving network issues.
:: Requirements  : Windows CMD, Administrator privileges
:: Notes         : A reboot may be required after running.
:: ============================================================

net session >nul 2>&1
if errorlevel 1 (
    echo ERROR: Run as Administrator.
    pause
    exit /b 1
)

echo ==================================================
echo Resetting Network Stack
echo ==================================================
echo.

ipconfig /release
ipconfig /renew
ipconfig /flushdns
netsh winsock reset
netsh int ip reset

echo.
echo Network reset commands completed.
echo Reboot recommended.
pause
exit /b 0
