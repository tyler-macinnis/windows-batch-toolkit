@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists all installed software on the system.
:: Usage         : Run directly.
:: Requirements  : Windows CMD
:: Notes         : Queries the 64-bit, 32-bit and current-user registry keys.
:: ============================================================

echo ==================================================
echo Installed Software
echo ==================================================
echo.
echo 64-bit applications:
echo --------------------------------------------------
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName 2>nul | findstr /I "DisplayName"

echo.
echo 32-bit applications (WOW64):
echo --------------------------------------------------
reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName 2>nul | findstr /I "DisplayName"

echo.
echo Installed for the current user only:
echo --------------------------------------------------
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall" /s /v DisplayName 2>nul | findstr /I "DisplayName"

echo.
pause
exit /b 0
