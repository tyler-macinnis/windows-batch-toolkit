@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================
:: Description   : Clears common temporary files from the current user temp directory.
:: Usage         : Run directly to clear user temp files.
:: Requirements  : Windows CMD
:: Notes         : Asks before deleting. Some locked files may be skipped.
:: ============================================================

:: Without TEMP the paths below become "\*" and would wipe the drive root.
if not defined TEMP (
    echo ERROR: TEMP is not set. Nothing was deleted.
    pause
    exit /b 1
)

echo Cleaning user temp directory...
echo Target: %TEMP%
echo.

set "CONFIRM="
set /p "CONFIRM=Delete everything in this folder? (Y/N): "
if /i not "%CONFIRM%"=="Y" (
    echo Cancelled. Nothing was deleted.
    pause
    exit /b 0
)

if exist "%TEMP%\*" (
    del /f /q "%TEMP%\*" >nul 2>&1
    for /d %%D in ("%TEMP%\*") do rd /s /q "%%~fD" >nul 2>&1
)

echo Temp cleanup complete.
pause
exit /b 0
