@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Runs a command and reports how long it took.
:: Usage         : time-command.bat <command> [arguments]
::                 Examples:
::                   time-command.bat npm run build
::                   time-command.bat ping -n 5 127.0.0.1
:: Requirements  : Windows CMD
:: Notes         : The command runs in a child cmd, so cd and set inside it don't
::                 carry over. Accurate to 1/100 second; works across midnight
::                 but not for runs longer than 24 hours. Exits with the
::                 command's own exit code.
:: ============================================================

if "%~1"=="" (
    echo Usage: time-command.bat ^<command^> [arguments]
    exit /b 1
)

call :now START
cmd /d /s /c "%*"
set "RC=%ERRORLEVEL%"
call :now END

set /a "T=END-START"
if %T% LSS 0 set /a "T+=8640000"
set /a "H=T/360000, M=T/6000%%60, S=T/100%%60, CS=T%%100, SECS=T/100"
if %M% LSS 10 set "M=0%M%"
if %S% LSS 10 set "S=0%S%"
if %CS% LSS 10 set "CS=0%CS%"

echo.
echo Elapsed:   %H%:%M%:%S%.%CS%  (%SECS%.%CS% seconds)
echo Exit code: %RC%
exit /b %RC%

:: Hundredths of a second since midnight, from %TIME% (any locale's separators).
:: The 1xx-100 trick stops set /a reading 08 and 09 as bad octal.
:now
set "NOW=%TIME: =0%"
for /f "tokens=1-4 delims=:.," %%a in ("%NOW%") do (
    set /a "%1=(((1%%a-100)*60+(1%%b-100))*60+(1%%c-100))*100+(1%%d-100)"
)
goto :eof
