@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Backs up all third-party drivers to a folder so you can reinstall them later.
:: Usage         : Run as Administrator.
::                 export-drivers.bat [destination folder]
::                 If no folder is given, uses %USERPROFILE%\driver-backup.
:: Requirements  : Windows CMD, Administrator privileges, Windows 10 1607 or later
:: Notes         : Uses pnputil /export-driver. Built-in Windows drivers are not
::                 exported (Windows reinstalls those itself). To reinstall:
::                   pnputil /add-driver "<folder>\*.inf" /subdirs /install
:: ============================================================

net session >nul 2>&1
if errorlevel 1 (
    echo ERROR: Run as Administrator.
    pause
    exit /b 1
)

set "DEST=%~1"
if not defined DEST set "DEST=%USERPROFILE%\driver-backup"

if not exist "%DEST%\" mkdir "%DEST%"
if not exist "%DEST%\" (
    echo ERROR: Could not create folder: "%DEST%"
    pause
    exit /b 1
)

echo ==================================================
echo Exporting drivers to "%DEST%"
echo ==================================================
echo.

pnputil /export-driver * "%DEST%"
if errorlevel 1 (
    echo.
    echo ERROR: pnputil reported a problem. See the messages above.
    pause
    exit /b 1
)

echo.
echo Done. To reinstall these drivers later, run as Administrator:
echo   pnputil /add-driver "%DEST%\*.inf" /subdirs /install
echo.
pause
exit /b 0
