@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Encodes or decodes Base64 text.
:: Usage         : Pass mode (encode/decode) and text, or run interactively.
::                 Quote the text: CMD splits unquoted arguments on spaces and '='.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Result is copied to clipboard.
:: ============================================================

set "MODE=%~1"
set "INPUT=%~2"

if defined MODE goto :check_mode
echo Select mode:
echo   1. Encode
echo   2. Decode
set /p "CHOICE="
if "%CHOICE%"=="1" set "MODE=encode"
if "%CHOICE%"=="2" set "MODE=decode"

:check_mode
if /i not "%MODE%"=="encode" if /i not "%MODE%"=="decode" (
    echo Invalid mode. Use: encode or decode
    goto :failed
)

if not defined INPUT (
    echo Enter text:
    set /p "INPUT="
)
if not defined INPUT (
    echo No input provided. Exiting.
    goto :failed
)

echo.

if /i "%MODE%"=="encode" (echo Encoded:) else (echo Decoded:)

:: PowerShell prints and copies the result, so CMD never parses decoded text.
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $u = [System.Text.Encoding]::UTF8; $r = if ($env:MODE -eq 'encode') { [Convert]::ToBase64String($u.GetBytes($env:INPUT)) } else { $u.GetString([Convert]::FromBase64String($env:INPUT)) }; $r; Set-Clipboard -Value $r"
if errorlevel 1 goto :failed

echo.
echo (Copied to clipboard)
:: Double-clicked (no argument): keep the window open to read the result.
if "%~1"=="" pause
exit /b 0

:failed
if "%~1"=="" pause
exit /b 1
