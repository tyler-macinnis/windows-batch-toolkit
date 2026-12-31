@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Counts files grouped by extension in a target folder.
:: Usage         : count-files-by-type.bat [directory]
::                 If no directory is provided, uses current directory.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Searches recursively, hidden files included. Most common type
::                 first. Counts files with no extension separately.
:: ============================================================

set "TARGET_DIR=%~1"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%CD%"

if not exist "%TARGET_DIR%" (
    echo ERROR: Target folder does not exist: "%TARGET_DIR%"
    pause
    exit /b 1
)

echo ==================================================
echo File Count by Type in:
echo "%TARGET_DIR%"
echo ==================================================
echo.

powershell -NoProfile -Command "$g = @(Get-ChildItem -LiteralPath $env:TARGET_DIR -Recurse -File -Force -ErrorAction SilentlyContinue | Group-Object { if ($_.Extension) { $_.Extension.ToLower() } else { '(no extension)' } } | Sort-Object Count -Descending); if ($g.Count -eq 0) { 'No files found.' }; $g | ForEach-Object { '{0,8}  {1}' -f $_.Count, $_.Name }"

echo.
pause
exit /b 0
