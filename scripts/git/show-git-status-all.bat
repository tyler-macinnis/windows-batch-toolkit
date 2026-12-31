@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows git status for every repo with uncommitted changes under a root folder.
:: Usage         : show-git-status-all.bat [directory]
::                 If no directory is provided, uses current directory.
:: Requirements  : Windows CMD, git
:: Notes         : Only reports repos with uncommitted changes.
:: ============================================================

set "ROOT_DIR=%~1"
if "%ROOT_DIR%"=="" set "ROOT_DIR=%CD%"

if not exist "%ROOT_DIR%" (
    echo ERROR: Root folder does not exist: "%ROOT_DIR%"
    pause
    exit /b 1
)

echo ==================================================
echo Git Status for all repos under:
echo "%ROOT_DIR%"
echo ==================================================
echo.

:: Wildcard on purpose: a plain "\.git" path lists the inside of .git when the root is itself a repo.
for /F "usebackq delims=" %%D in (`dir /AD /B /S "%ROOT_DIR%\*.git" 2^>nul`) do (
    if /I "%%~nxD"==".git" for %%P in ("%%D\..") do (
        pushd "%%~fP"
        git status --porcelain 2>nul | findstr "." >nul && (
            echo --------------------------------------------------
            echo Repo: %%~fP
            echo --------------------------------------------------
            git status --short
            echo.
        )
        popd
    )
)

echo Done. Clean repos are not listed.
pause
exit /b 0
