@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows commit counts per author for the current repository.
:: Usage         : Run from inside a Git repository.
:: Requirements  : Windows CMD, git
:: Notes         : Counts commits reachable from HEAD, excluding merge commits.
:: ============================================================

git rev-parse --verify --quiet HEAD >nul 2>&1
if errorlevel 1 (
    echo ERROR: Not a Git repository, or it has no commits yet.
    pause
    exit /b 1
)

echo.
echo Commits per author (most first):
echo.
:: HEAD is required: without a revision, shortlog reads from stdin when it is not a console.
git shortlog -sn --no-merges HEAD

echo.
for /f %%N in ('git rev-list --count --no-merges HEAD') do echo Total commits: %%N
echo.
pause
exit /b 0
