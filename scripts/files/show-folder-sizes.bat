@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================
:: Description   : Shows the disk size of every immediate subfolder in a target directory.
:: Usage         : show-folder-sizes.bat [directory]
::                 If no directory is provided, uses current directory.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Sizes include all files recursively. Large trees may take a moment.
:: ============================================================

set "TARGET_DIR=%~1"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%CD%"

if not exist "%TARGET_DIR%" (
    echo ERROR: Target folder does not exist: "%TARGET_DIR%"
    pause
    exit /b 1
)

echo ==================================================
echo Folder Sizes in: "%TARGET_DIR%"
echo ==================================================
echo.

powershell -NoProfile -Command "Get-ChildItem -LiteralPath $env:TARGET_DIR -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object { $s = (Get-ChildItem -LiteralPath $_.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum; if (-not $s) { $s = 0 }; '{0,15:N0} bytes   {1}' -f $s, $_.Name }"

echo.
pause
exit /b 0
