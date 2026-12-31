@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Switches Windows and apps between light and dark mode.
:: Usage         : toggle-dark-mode.bat [dark|light]
::                 With no argument, switches to the opposite of the current mode.
:: Requirements  : Windows CMD, Windows 10 or later
:: Notes         : Changes only the current user's setting (HKCU). Most windows
::                 switch at once; a few apps need a restart to notice.
:: ============================================================

set "KEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
set "WANT=%~1"

if not defined WANT (
    set "WANT=dark"
    for /f "tokens=3" %%A in ('reg query "%KEY%" /v AppsUseLightTheme 2^>nul ^| findstr "AppsUseLightTheme"') do (
        if "%%A"=="0x0" set "WANT=light"
    )
)

if /i "%WANT%"=="dark" (
    set "LIGHT=0"
) else if /i "%WANT%"=="light" (
    set "LIGHT=1"
) else (
    echo ERROR: Unknown mode "%WANT%". Use: dark or light
    exit /b 1
)

reg add "%KEY%" /v AppsUseLightTheme /t REG_DWORD /d %LIGHT% /f >nul || goto :failed
reg add "%KEY%" /v SystemUsesLightTheme /t REG_DWORD /d %LIGHT% /f >nul || goto :failed

echo Switched to %WANT% mode.
exit /b 0

:failed
echo ERROR: Could not change the theme setting.
exit /b 1
