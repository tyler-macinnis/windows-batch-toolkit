@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shuts down or restarts the PC after a number of minutes, or cancels it.
:: Usage         : schedule-shutdown.bat [minutes] [restart]
::                 schedule-shutdown.bat cancel
::                 Examples:
::                   schedule-shutdown.bat 30           (shut down in 30 minutes)
::                   schedule-shutdown.bat 10 restart   (restart in 10 minutes)
::                 With no arguments, asks for the minutes.
:: Requirements  : Windows CMD
:: Notes         : Uses shutdown.exe. Windows shows a warning before it happens.
::                 Only one shutdown can be scheduled at a time.
:: ============================================================

set "MIN=%~1"
set "MODE=%~2"
set "ASKED="

if /i "%MIN%"=="cancel" goto :cancel

if not defined MIN (
    set "ASKED=1"
    set /p "MIN=Shut down in how many minutes? "
)

:: Digits only, at most 7 of them, then strip leading zeros so set /a
:: doesn't read the number as octal.
set "BAD="
if not defined MIN set "BAD=1"
if defined MIN for /f "delims=0123456789" %%A in ("%MIN%") do set "BAD=1"
if not defined BAD if not "%MIN:~7%"=="" set "BAD=1"
if defined BAD goto :bad_minutes
:strip
if "%MIN:~0,1%"=="0" if not "%MIN%"=="0" (
    set "MIN=%MIN:~1%"
    goto :strip
)
:: shutdown /t accepts at most 315360000 seconds (10 years).
if %MIN% LSS 1 goto :bad_minutes
if %MIN% GTR 5256000 goto :bad_minutes

set "FLAG=/s"
set "WHAT=Shutdown"
if /i "%MODE%"=="restart" (
    set "FLAG=/r"
    set "WHAT=Restart"
) else if defined MODE (
    echo ERROR: Unknown option "%MODE%". Use: restart
    exit /b 1
)

set /a "SEC=MIN*60"
shutdown %FLAG% /t %SEC% /c "%WHAT% scheduled by schedule-shutdown.bat"
if errorlevel 1 (
    echo ERROR: Could not schedule it. If one is already scheduled, run:
    echo   schedule-shutdown.bat cancel
    if defined ASKED pause
    exit /b 1
)

echo %WHAT% scheduled in %MIN% minute(s).
echo To cancel: schedule-shutdown.bat cancel
if defined ASKED pause
exit /b 0

:cancel
shutdown /a >nul 2>&1
if errorlevel 1 (
    echo No shutdown or restart was scheduled.
    exit /b 1
)
echo Scheduled shutdown cancelled.
exit /b 0

:bad_minutes
echo ERROR: Minutes must be a whole number from 1 to 5256000.
if defined ASKED pause
exit /b 1
