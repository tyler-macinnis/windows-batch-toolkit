@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================
:: Description   : Lists files larger than a specified size in MB under a target folder.
:: Usage         : list-large-files.bat [directory] [min_size_mb]
::                 If no directory is provided, uses current directory.
::                 If no size is provided, defaults to 100 MB.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Output is saved beside the script. Largest files listed first.
:: ============================================================

set "TARGET_DIR=%~1"
set "MIN_MB=%~2"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%CD%"
if "%MIN_MB%"=="" set "MIN_MB=100"
set "OUTPUT_FILE=%~dp0large-files-report.txt"

if not exist "%TARGET_DIR%" (
    echo ERROR: Target folder does not exist: "%TARGET_DIR%"
    pause
    exit /b 1
)

echo Scanning: "%TARGET_DIR%"
echo Minimum Size: %MIN_MB% MB
echo Output: "%OUTPUT_FILE%"
echo.

echo Large files report for "%TARGET_DIR%" > "%OUTPUT_FILE%"
echo Minimum size: %MIN_MB% MB >> "%OUTPUT_FILE%"
echo. >> "%OUTPUT_FILE%"

powershell -NoProfile -Command "Get-ChildItem -LiteralPath $env:TARGET_DIR -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Length -ge [double]$env:MIN_MB * 1MB } | Sort-Object Length -Descending | ForEach-Object { '{0} | {1:N0} MB' -f $_.FullName, ($_.Length / 1MB) }" >> "%OUTPUT_FILE%"

type "%OUTPUT_FILE%"

echo.
echo Scan complete.
pause
exit /b 0
