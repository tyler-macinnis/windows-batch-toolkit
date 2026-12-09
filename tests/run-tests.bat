@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Smoke tests for scripts with real logic (number conversion, system reports).
:: Usage         : Run directly from anywhere. Exits 0 if all pass, 1 otherwise.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Add a "call :check" (convert-number) or "call :smoke" line per expected result.
:: ============================================================

set "CONVERT=%~dp0..\scripts\dev\convert-number.bat"
set "FAIL=0"

echo ==================================================
echo Running toolkit tests
echo ==================================================
echo.

:: convert-number: each check runs the script and greps for a value
:: that only appears in correct output (not in the echoed input).
call :check "hex FF"   "255"
call :check "dec 255"  "FF"
call :check "bin 1111" "15"
call :check "oct 20"   "16"
call :check "oct 0"    "Decimal:      0"

:: System reports: grep for text from the last section, which only prints
:: if the embedded PowerShell parsed and ran to the end.
call :smoke "show-system-status.bat" "processes running"
call :smoke "show-system-info.bat"   "NETWORK ADAPTERS"

echo.
echo ==================================================
if %FAIL%==0 (
    echo ALL TESTS PASSED
    echo ==================================================
    exit /b 0
)
echo %FAIL% TEST^(S^) FAILED
echo ==================================================
exit /b 1

:check
call "%CONVERT%" %~1 | findstr /C:"%~2" >nul
if errorlevel 1 (
    echo   FAIL: convert-number.bat %~1  ^(expected "%~2"^)
    set /A FAIL+=1
) else (
    echo   PASS: convert-number.bat %~1
)
goto :eof

:smoke
call "%~dp0..\scripts\system\%~1" < nul | findstr /C:"%~2" >nul
if errorlevel 1 (
    echo   FAIL: %~1  ^(expected "%~2"^)
    set /A FAIL+=1
) else (
    echo   PASS: %~1
)
goto :eof
