@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================
:: Description   : Encodes or decodes Base64 text.
:: Usage         : Pass mode (encode/decode) and text, or run interactively.
::                 Quote the text: CMD splits unquoted arguments on spaces and '='.
:: Requirements  : Windows CMD, PowerShell
:: Notes         : Result is copied to clipboard.
:: ============================================================

set "MODE=%~1"
set "INPUT=%~2"

if "%MODE%"=="" (
    echo Select mode:
    echo   1. Encode
    echo   2. Decode
    set /p "CHOICE="
    if "!CHOICE!"=="1" set "MODE=encode"
    if "!CHOICE!"=="2" set "MODE=decode"
)

if /i not "%MODE%"=="encode" if /i not "%MODE%"=="decode" (
    echo Invalid mode. Use: encode or decode
    exit /b 1
)

if "%INPUT%"=="" (
    echo Enter text:
    set /p "INPUT="
)

if "%INPUT%"=="" (
    echo No input provided. Exiting.
    exit /b 1
)

echo.

if /i "%MODE%"=="encode" (echo Encoded:) else (echo Decoded:)

:: PowerShell prints and copies the result, so CMD never parses decoded text.
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $u = [System.Text.Encoding]::UTF8; $r = if ($env:MODE -eq 'encode') { [Convert]::ToBase64String($u.GetBytes($env:INPUT)) } else { $u.GetString([Convert]::FromBase64String($env:INPUT)) }; $r; Set-Clipboard -Value $r"
if errorlevel 1 exit /b 1

echo.
echo (Copied to clipboard)
exit /b 0
