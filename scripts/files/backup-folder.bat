@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Backs up one folder to another using robocopy.
:: Usage         : backup-folder.bat [source] [destination]
::                 If not provided, prompts for source and destination.
:: Requirements  : Windows CMD, robocopy
:: Notes         : Review paths before running.
:: ============================================================

set "SOURCE_DIR=%~1"
set "DEST_DIR=%~2"
:: Delayed expansion starts only after the arguments are read: it would strip any "!" from them.
setlocal EnableDelayedExpansion

if "!SOURCE_DIR!"=="" (
    set /P "SOURCE_DIR=Enter source folder: "
)
if "!DEST_DIR!"=="" (
    set /P "DEST_DIR=Enter destination folder: "
)
:: Drag-and-drop into the prompt adds quotes; strip them.
if defined SOURCE_DIR set "SOURCE_DIR=!SOURCE_DIR:"=!"
if defined DEST_DIR set "DEST_DIR=!DEST_DIR:"=!"

echo Source      : !SOURCE_DIR!
echo Destination : !DEST_DIR!
echo.

if not exist "!SOURCE_DIR!" (
    echo ERROR: Source folder does not exist.
    pause
    exit /b 1
)

if not exist "!DEST_DIR!" (
    mkdir "!DEST_DIR!"
)

:: robocopy reads \" as an escaped quote, so double a trailing backslash.
if "!SOURCE_DIR:~-1!"=="\" set "SOURCE_DIR=!SOURCE_DIR!\"
if defined DEST_DIR if "!DEST_DIR:~-1!"=="\" set "DEST_DIR=!DEST_DIR!\"
robocopy "!SOURCE_DIR!" "!DEST_DIR!" /E /R:1 /W:1
:: robocopy exit codes 8 and above mean some files were not copied.
if errorlevel 8 (
    echo.
    echo ERROR: Backup FAILED. Some files were not copied. See robocopy output above.
    pause
    exit /b 1
)

echo.
echo Backup complete.
pause
exit /b 0
