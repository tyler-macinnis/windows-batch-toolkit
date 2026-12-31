@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Deletes local branches that are already merged into the base branch.
:: Usage         : clean-merged-branches.bat [base-branch]
::                 If no base is provided, uses main, then master.
:: Requirements  : Windows CMD, git
:: Notes         : Lists the branches and asks before deleting anything.
::                 Never deletes the base, the current branch, main, master or develop.
::                 Local branches only; remote branches are not touched.
::                 Update the base branch first (git pull) so the list is current.
::                 Git prints each deleted branch's commit so it can be restored.
:: ============================================================

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo ERROR: Current directory is not a Git repository.
    pause
    exit /b 1
)

set "BASE=%~1"
if not defined BASE git show-ref --verify --quiet refs/heads/main && set "BASE=main"
if not defined BASE git show-ref --verify --quiet refs/heads/master && set "BASE=master"
if not defined BASE (
    echo ERROR: No main or master branch found. Pass the base branch, e.g.:
    echo        clean-merged-branches.bat develop
    pause
    exit /b 1
)

git rev-parse --verify --quiet "%BASE%^{commit}" >nul
if errorlevel 1 (
    echo ERROR: Branch not found: %BASE%
    pause
    exit /b 1
)

set "CURRENT="
for /f "delims=" %%C in ('git branch --show-current') do set "CURRENT=%%C"

echo.
echo Local branches already merged into %BASE%:
echo.
set "FOUND=0"
set "MODE=list"
for /f "delims=" %%B in ('git for-each-ref --merged "%BASE%" --format "%%(refname:short)" refs/heads') do call :handle "%%B"

if "%FOUND%"=="0" (
    echo   None. Nothing to clean up.
    echo.
    pause
    exit /b 0
)

echo.
set "CONFIRM="
set /P "CONFIRM=Delete these %FOUND% branch(es)? (Y/N): "
if /I not "%CONFIRM%"=="Y" (
    echo Aborted. Nothing was deleted.
    pause
    exit /b 0
)

echo.
set "FAILED=0"
set "MODE=delete"
for /f "delims=" %%B in ('git for-each-ref --merged "%BASE%" --format "%%(refname:short)" refs/heads') do call :handle "%%B"

echo.
if not "%FAILED%"=="0" (
    echo ERROR: %FAILED% branch^(es^) could not be deleted.
    pause
    exit /b 1
)
echo Done.
pause
exit /b 0

:: Lists or deletes one branch, skipping protected ones.
:handle
set "B=%~1"
if /i "%B%"=="%BASE%" goto :eof
if /i "%B%"=="%CURRENT%" goto :eof
for %%P in (main master develop) do if /i "%B%"=="%%P" goto :eof
:: No brackets around the echo: a ")" in a branch name would close them early.
if "%MODE%"=="delete" goto :delete
echo   %B%
set /A FOUND+=1
goto :eof

:delete
:: -D, not -d: -d checks against HEAD, but --merged already proved the branch is in %BASE%.
git branch -D "%B%"
if errorlevel 1 set /A FAILED+=1
goto :eof
