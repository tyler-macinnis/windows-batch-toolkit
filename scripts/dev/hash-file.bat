@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Calculates hash of a file (MD5, SHA1, SHA256).
:: Usage         : Pass file path. Optionally pass algorithm (md5, sha1, sha256).
:: Requirements  : Windows CMD, CertUtil
:: Notes         : Default algorithm is SHA256. Hash is copied to clipboard.
:: ============================================================

set "FILE_PATH=%~1"
set "ALGORITHM=%~2"

if not defined FILE_PATH (
    echo Enter file path:
    set /p "FILE_PATH="
)
:: Drag-and-drop into the prompt adds quotes; strip them.
if defined FILE_PATH set "FILE_PATH=%FILE_PATH:"=%"

if not defined FILE_PATH (
    echo No file specified. Exiting.
    goto :failed
)

if not exist "%FILE_PATH%" (
    echo File not found: "%FILE_PATH%"
    goto :failed
)

if "%ALGORITHM%"=="" set "ALGORITHM=SHA256"

:: Normalize algorithm name for certutil
set "ALGORITHM=%ALGORITHM: =%"

echo.
echo File: "%FILE_PATH%"
echo Algorithm: %ALGORITHM%
echo.

:: Calculate hash using certutil
for /f "skip=1 tokens=*" %%H in ('certutil -hashfile "%FILE_PATH%" %ALGORITHM% 2^>nul') do (
    set "HASH=%%H"
    goto :got_hash
)

echo Failed to calculate hash. Check if algorithm is valid.
echo Valid algorithms: MD5, SHA1, SHA256, SHA384, SHA512
goto :failed

:got_hash
:: Remove spaces from hash
set "HASH=%HASH: =%"

:: Check if it's actually the hash (not the completion message)
echo %HASH% | findstr /i "certutil" >nul
if %ERRORLEVEL%==0 (
    echo Failed to parse hash output.
    goto :failed
)

echo %HASH%
echo %HASH%| clip

echo.
echo (Copied to clipboard)
:: Double-clicked (no argument): keep the window open to read the result.
if "%~1"=="" pause
exit /b 0

:failed
if "%~1"=="" pause
exit /b 1
