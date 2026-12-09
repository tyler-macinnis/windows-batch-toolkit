@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : URL-encodes or decodes text.
:: Usage         : url-encode.bat [encode|decode] ["text"]
::                 Quote the text: CMD splits unquoted arguments on spaces,
::                 and & | < > need quotes too. With no arguments, asks for both.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Encoding escapes everything except letters, digits and - _ . ~
::                 Decoding also turns + into a space, as in query strings.
::                 Result is copied to clipboard.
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
    exit /b 1
)

if not defined INPUT (
    echo Enter text:
    set /p "INPUT="
)
if not defined INPUT (
    echo No input provided. Exiting.
    exit /b 1
)

echo.
if /i "%MODE%"=="encode" (echo Encoded:) else (echo Decoded:)

:: PowerShell prints and copies the result, so CMD never parses it.
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $r = if ($env:MODE -eq 'encode') { [Uri]::EscapeDataString($env:INPUT) } else { [Net.WebUtility]::UrlDecode($env:INPUT) }; $r; Set-Clipboard -Value $r"
if errorlevel 1 exit /b 1

echo.
echo (Copied to clipboard)
exit /b 0
