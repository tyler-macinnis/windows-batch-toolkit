@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Launches the Windows Disk Cleanup utility.
:: Usage         : Run directly. Optionally pass drive letter (e.g., C:).
:: Requirements  : Windows CMD
:: Notes         : Use /sageset:n to configure, /sagerun:n to run saved config.
:: ============================================================

set "DRIVE=%~1"
:: Remove colon if present (outside the if block, so the next line sees it)
if defined DRIVE set "DRIVE=%DRIVE::=%"

echo Launching Disk Cleanup...

if "%DRIVE%"=="" (
    start cleanmgr
) else (
    start cleanmgr /d %DRIVE%
)

exit /b 0
