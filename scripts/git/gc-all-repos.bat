@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Runs git gc --aggressive on all Git repos under a directory.
:: Usage         : gc-all-repos.bat [directory]
::                 If no directory is provided, uses the current working directory.
:: Requirements  : Windows CMD, git
:: Notes         : Aggressive GC can take a long time on large repos.
::                 No --prune=now: it can corrupt a repo another process is
::                 writing to, and destroys dropped stashes at once.
:: ============================================================

set "ROOT_DIR=%~1"
if "%ROOT_DIR%"=="" set "ROOT_DIR=%CD%"

if not exist "%ROOT_DIR%" (
    echo ERROR: Directory does not exist: "%ROOT_DIR%"
    pause
    exit /b 1
)

echo ==================================================
echo Running git gc on all repos under:
echo "%ROOT_DIR%"
echo ==================================================
echo.

set "REPOS_FOUND=0"
set "REPOS_DONE=0"
set "REPOS_FAILED=0"

:: Wildcard on purpose: a plain "\.git" path lists the inside of .git when the root is itself a repo.
for /F "usebackq delims=" %%D in (`dir /AD /B /S "%ROOT_DIR%\*.git" 2^>nul`) do (
    if /I "%%~nxD"==".git" for %%P in ("%%D\..") do (
        call :process_repo "%%~fP"
    )
)
goto :summary

:process_repo
set /A REPOS_FOUND+=1
echo --------------------------------------------------
for %%R in ("%~1") do echo Optimizing: %%~R
echo --------------------------------------------------
pushd "%~1"

git gc --aggressive
if errorlevel 1 (
    echo FAILED: git gc reported an error.
    set /A REPOS_FAILED+=1
) else (
    echo Done.
    set /A REPOS_DONE+=1
)

popd
echo.
exit /b 0

:summary
echo ==================================================
echo Summary
echo ==================================================
echo Repos found   : %REPOS_FOUND%
echo Repos optimized: %REPOS_DONE%
echo Repos failed   : %REPOS_FAILED%
echo ==================================================
pause
if not "%REPOS_FAILED%"=="0" exit /b 1
exit /b 0