@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Smoke tests for scripts with real logic (number conversion, system reports).
:: Usage         : Run directly from anywhere. Exits 0 if all pass, 1 otherwise.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Add a "call :check" (convert-number), "call :smoke" (scripts\system)
::                 or "call :run" (any script, with args) line per expected result.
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
call :smoke "show-pending-reboot.bat" "Result:"
call :smoke "show-crash-history.bat"  "Application crashes"
call :smoke "show-update-history.bat" "Defender definition updates hidden"

:: Other scripts: call :run "<path under scripts>" "<args>" "<expected substring>"
call :run "dev\convert-epoch.bat" "0"                    "1970-01-01 00:00:00 UTC"
call :run "dev\convert-epoch.bat" "1700000000000"        "2023-11-14 22:13:20 UTC"
call :run "dev\convert-epoch.bat" "2023-11-14T22:13:20Z" "Unix seconds:  1700000000"
call :run "dev\convert-epoch.bat" "banana"               "ERROR"
call :run "dev\generate-password.bat" "5"                "between 8 and 128"
call :run "dev\kill-port.bat" "70000"                    "from 1 to 65535"

:: Git scripts read the repo they run in, so run them from this one.
pushd "%~dp0.."
call :run "git\show-git-authors.bat"    "" "Total commits:"
call :run "git\find-large-git-files.bat" "3" "file versions in history"
popd

call :test_clean_merged

:: The README total must match the scripts on disk (fix: count-scripts.bat update).
call :run "..\count-scripts.bat" "" "README total is up to date"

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

:run
call "%~dp0..\scripts\%~1" %~2 < nul | findstr /C:"%~3" >nul
if errorlevel 1 (
    echo   FAIL: %~1 %~2  ^(expected "%~3"^)
    set /A FAIL+=1
) else (
    echo   PASS: %~1 %~2
)
goto :eof

:: clean-merged-branches deletes data, so test it for real in a throwaway repo:
:: it must delete merged-b and keep main, develop, the current and the unmerged branch.
:test_clean_merged
set "REPO=%TEMP%\wbt-clean-merged-%RANDOM%%RANDOM%"
mkdir "%REPO%" || goto :eof
pushd "%REPO%"
set "G=git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false"
git init -q -b main
%G% commit -q --allow-empty -m init
git branch merged-a
git branch merged-b
git branch develop
git checkout -q -b unmerged
%G% commit -q --allow-empty -m work
git checkout -q merged-a
echo Y| call "%~dp0..\scripts\git\clean-merged-branches.bat" >nul
set "BRANCHES="
for /f "delims=" %%Q in ('git branch --format "%%(refname:short)"') do call set "BRANCHES=%%BRANCHES%% %%Q"
popd
rmdir /s /q "%REPO%"
if "%BRANCHES%"==" develop main merged-a unmerged" (
    echo   PASS: git\clean-merged-branches.bat
) else (
    echo   FAIL: git\clean-merged-branches.bat  ^(branches left:%BRANCHES%^)
    set /A FAIL+=1
)
goto :eof
