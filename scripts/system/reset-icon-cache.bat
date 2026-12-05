@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Resets the Windows icon cache to fix corrupted or missing icons.
:: Usage         : Run as Administrator.
:: Requirements  : Windows CMD, Administrator privileges
:: Notes         : This will restart Explorer and may briefly interrupt your desktop.
:: ============================================================

echo Resetting Windows icon cache...
echo.

echo Stopping Explorer...
taskkill /im explorer.exe /f

del /a /q "%localappdata%\IconCache.db" >nul 2>&1
del /a /q "%localappdata%\Microsoft\Windows\Explorer\iconcache*.db" >nul 2>&1

echo Starting Explorer...
start %windir%\explorer.exe

echo.
echo Icon cache has been reset.
exit /b 0
