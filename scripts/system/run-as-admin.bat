@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Relaunches this script with Administrator rights via the normal UAC prompt.
:: Usage         : Run directly. Accept the UAC prompt when it appears.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Opens an elevated command prompt. Edit the ":elevated" section
::                 to run your own commands with Administrator rights.
:: ============================================================

net session >nul 2>&1
if %errorlevel%==0 goto :elevated

echo Requesting Administrator rights...
set "SELF=%~f0"
powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -Verb RunAs"
exit /b 0

:elevated
echo ============================================================
echo   Running with Administrator rights
echo ============================================================
echo.
echo Add your elevated commands below this line.
echo.

:: Example: open an elevated command prompt in this folder.
start "" cmd /k cd /d "%~dp0"

exit /b 0
