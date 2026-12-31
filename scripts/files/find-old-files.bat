@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists files not modified in the last N days.
:: Usage         : find-old-files.bat [directory] [days]
::                 If no directory is provided, uses current directory.
::                 If no days value is provided, defaults to 90.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Adjust days parameter to control the age threshold.
:: ============================================================

set "TARGET_DIR=%~1"
set "DAYS_OLD=%~2"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%CD%"
if "%DAYS_OLD%"=="" set "DAYS_OLD=90"

if not exist "%TARGET_DIR%" (
    echo ERROR: Target folder does not exist: "%TARGET_DIR%"
    pause
    exit /b 1
)

echo ==================================================
echo Files not modified in the last %DAYS_OLD% days
echo Target: "%TARGET_DIR%"
echo ==================================================
echo.

powershell -NoProfile -Command "$d = 0; if (-not [int]::TryParse($env:DAYS_OLD, [ref]$d) -or $d -lt 0) { 'ERROR: Days must be a whole number, 0 or more.'; exit 1 }; $f = @(Get-ChildItem -LiteralPath $env:TARGET_DIR -Recurse -File -ErrorAction SilentlyContinue | Where-Object LastWriteTime -lt (Get-Date).AddDays(-$d)); if ($f.Count -eq 0) { 'No files found older than ' + $d + ' days.' }; $f | ForEach-Object { '{0:yyyy-MM-dd HH:mm}  {1}' -f $_.LastWriteTime, $_.FullName }"

if errorlevel 1 (
    pause
    exit /b 1
)

echo.
pause
exit /b 0
