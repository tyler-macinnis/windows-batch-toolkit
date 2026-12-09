<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists the files changed most often in the current repository.
:: Usage         : show-git-churn.bat [count] [since]
::                 Examples:
::                   show-git-churn.bat              (top 20, all history)
::                   show-git-churn.bat 10 "6 months ago"
::                   show-git-churn.bat 30 2025-01-01
:: Requirements  : Windows CMD, Windows PowerShell 5.1, Git
:: Notes         : Run inside a Git repository. Counts non-merge commits that
::                 touched each file. Files changed often tend to collect bugs.
::                 Files that no longer exist are marked (deleted).
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "COUNT=%~1"
if not defined COUNT set "COUNT=20"
set "SINCE=%~2"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$count = 0
if (-not [int]::TryParse("$env:COUNT", [ref]$count) -or $count -lt 1) {
    Write-Host 'ERROR: Count must be a positive number.' -ForegroundColor Red
    exit 1
}

git rev-parse --is-inside-work-tree 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'ERROR: Not inside a Git repository.' -ForegroundColor Red
    exit 1
}

# Read git's UTF-8 output correctly and keep non-ASCII paths unescaped.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$range = @()
if ($env:SINCE) { $range = @("--since=$env:SINCE") }

$changes = New-Object 'Collections.Generic.Dictionary[string,int]'
foreach ($path in git -c core.quotePath=false log --no-merges --format= --name-only @range) {
    if ($path) { $changes[$path] = 1 + $(if ($changes.ContainsKey($path)) { $changes[$path] } else { 0 }) }
}
$commits = git rev-list --no-merges --count @range HEAD
$current = New-Object 'Collections.Generic.HashSet[string]'
foreach ($path in git -c core.quotePath=false ls-files --full-name -- :/) { [void]$current.Add($path) }

$period = if ($env:SINCE) { "since $env:SINCE" } else { 'in all history' }
Write-Host ''
Write-Host "  Most-changed files $period" -ForegroundColor Yellow
Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
Write-Host ('  {0,7}  {1}' -f 'Commits', 'File') -ForegroundColor DarkGray

$top = $changes.GetEnumerator() | Sort-Object @{ Expression = 'Value'; Descending = $true }, @{ Expression = 'Key' } | Select-Object -First $count
foreach ($t in $top) {
    if ($current.Contains($t.Key)) {
        Write-Host ('  {0,7}  {1}' -f $t.Value, $t.Key)
    } else {
        Write-Host ('  {0,7}  {1} (deleted)' -f $t.Value, $t.Key) -ForegroundColor DarkGray
    }
}

Write-Host ''
Write-Host "  $commits commits scanned, $($changes.Count) files touched."
exit 0
