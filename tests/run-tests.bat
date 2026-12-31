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
call :smoke "show-defender-status.bat" "Overall:"
call :smoke "show-boot-history.bat"    "boot(s) shown"
call :smoke "show-usb-devices.bat"     "USB drive(s) connected"
call :smoke "show-display-info.bat"    "monitor(s) connected"
call :smoke "show-running-services.bat" "SERVICE_NAME"
call :smoke "show-event-log-errors.bat" "TimeCreated"

:: Other scripts: call :run "<path under scripts>" "<args>" "<expected substring>"
call :run "dev\convert-epoch.bat" "0"                    "1970-01-01 00:00:00 UTC"
call :run "dev\convert-epoch.bat" "1700000000000"        "2023-11-14 22:13:20 UTC"
call :run "dev\convert-epoch.bat" "2023-11-14T22:13:20Z" "Unix seconds:  1700000000"
call :run "dev\convert-epoch.bat" "banana"               "ERROR"
call :run "dev\generate-password.bat" "5"                "between 8 and 128"
call :run "dev\kill-port.bat" "70000"                    "from 1 to 65535"
call :run "dev\time-command.bat" "cmd /c exit 0"         "Elapsed:"
call :run "system\schedule-shutdown.bat" "abc"           "whole number from 1"
call :run "system\toggle-dark-mode.bat" "purple"         "Unknown mode"
call :run "network\check-ssl-cert.bat" "example.com:99999" "from 1 to 65535"
call :run "fun\roll-dice.bat" "3d1+2"                    "Total: 5"
call :run "fun\roll-dice.bat" "banana"                   "ERROR"
call :run "fun\guess-the-number.bat" ""                  "The number was"
call :run "fun\countdown-timer.bat" "1s"                 "Time's up"
call :run "network\show-open-ports.bat" ""               "UDP"

:: Git scripts read the repo they run in, so run them from this one.
pushd "%~dp0.."
call :run "git\show-git-authors.bat"    "" "Total commits:"
call :run "git\find-large-git-files.bat" "3" "file versions in history"
call :run "git\show-git-churn.bat"       "3" "commits scanned"
popd

call :test_clean_merged
call :test_format_json
call :test_file_finders
call :test_trailing_backslash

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
:: it must delete merged-b and "feat(x)" (brackets in a name once broke the script)
:: and keep main, develop, the current and the unmerged branch.
:test_clean_merged
set "REPO=%TEMP%\wbt-clean-merged-%RANDOM%%RANDOM%"
mkdir "%REPO%" || goto :eof
pushd "%REPO%"
set "G=git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false"
git init -q -b main
%G% commit -q --allow-empty -m init
git branch merged-a
git branch merged-b
git branch "feat(x)"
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

:: format-json must re-indent exactly, keep empty {} [] on one line,
:: and leave punctuation inside strings alone.
:test_format_json
set "DIR=%TEMP%\wbt-json-%RANDOM%%RANDOM%"
mkdir "%DIR%" || goto :eof
> "%DIR%\in.json" echo {"a":[1,2],"b":{},"c":"x, {y}: z","d":[ ]}
> "%DIR%\want.json" (
    echo {
    echo   "a": [
    echo     1,
    echo     2
    echo   ],
    echo   "b": {},
    echo   "c": "x, {y}: z",
    echo   "d": []
    echo }
)
call "%~dp0..\scripts\dev\format-json.bat" "%DIR%\in.json" > "%DIR%\got.json" < nul
fc /b "%DIR%\want.json" "%DIR%\got.json" >nul
if errorlevel 1 (
    echo   FAIL: dev\format-json.bat  ^(output differs from expected^)
    set /A FAIL+=1
) else (
    echo   PASS: dev\format-json.bat
)
> "%DIR%\bad.json" echo {'a':'x, y'}
call "%~dp0..\scripts\dev\format-json.bat" "%DIR%\bad.json" < nul | findstr /C:"double quotes" >nul
if errorlevel 1 (
    echo   FAIL: dev\format-json.bat  ^(single-quoted strings not refused^)
    set /A FAIL+=1
) else (
    echo   PASS: dev\format-json.bat  ^(refuses single-quoted strings^)
)
rmdir /s /q "%DIR%"
goto :eof

:: find-duplicate-files and find-empty-folders, on a throwaway tree:
:: dups\one.txt = dups\sub\two.txt; empty\a\b is empty; empty\c holds a file.
:: Deleting must remove a and a\b and keep c and its file.
:test_file_finders
set "DIR=%TEMP%\wbt-files-%RANDOM%%RANDOM%"
mkdir "%DIR%\dups\sub" "%DIR%\empty\a\b" "%DIR%\empty\c" || goto :eof
> "%DIR%\dups\one.txt" echo same
> "%DIR%\dups\sub\two.txt" echo same
> "%DIR%\dups\three.txt" echo different
> "%DIR%\empty\c\keep.txt" echo keep
call "%~dp0..\scripts\files\find-duplicate-files.bat" "%DIR%\dups" < nul | findstr /C:"1 set of duplicates" >nul
if errorlevel 1 (
    echo   FAIL: files\find-duplicate-files.bat  ^(expected "1 set of duplicates"^)
    set /A FAIL+=1
) else (
    echo   PASS: files\find-duplicate-files.bat
)
echo y| call "%~dp0..\scripts\files\find-empty-folders.bat" "%DIR%\empty" delete >nul
if not exist "%DIR%\empty\a\" if exist "%DIR%\empty\c\keep.txt" (
    echo   PASS: files\find-empty-folders.bat delete
    goto :file_finders_done
)
echo   FAIL: files\find-empty-folders.bat delete  ^(wrong folders left^)
set /A FAIL+=1
:file_finders_done
rmdir /s /q "%DIR%"
goto :eof

:: find-old-files and backup-folder must accept a folder path that ends in "\"
:: (as in "D:\"): forfiles and robocopy both misread one.
:test_trailing_backslash
set "DIR=%TEMP%\wbt-slash-%RANDOM%%RANDOM%"
mkdir "%DIR%\src" || goto :eof
> "%DIR%\src\old.txt" echo old
powershell -NoProfile -Command "(Get-Item -LiteralPath (Join-Path $env:DIR 'src\old.txt')).LastWriteTime = (Get-Date).AddDays(-400)"
call "%~dp0..\scripts\files\find-old-files.bat" "%DIR%\src\" 90 < nul | findstr /C:"old.txt" >nul
if errorlevel 1 (
    echo   FAIL: files\find-old-files.bat  ^(folder ending in a backslash^)
    set /A FAIL+=1
) else (
    echo   PASS: files\find-old-files.bat  ^(folder ending in a backslash^)
)
call "%~dp0..\scripts\files\backup-folder.bat" "%DIR%\src\" "%DIR%\dst\" < nul >nul
if exist "%DIR%\dst\old.txt" (
    echo   PASS: files\backup-folder.bat  ^(folders ending in a backslash^)
) else (
    echo   FAIL: files\backup-folder.bat  ^(folders ending in a backslash^)
    set /A FAIL+=1
)
rmdir /s /q "%DIR%"
goto :eof
