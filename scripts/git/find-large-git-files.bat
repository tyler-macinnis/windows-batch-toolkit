<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists the largest files stored anywhere in the repository's history.
:: Usage         : find-large-git-files.bat [count]
::                 If no count is provided, defaults to 20 files.
:: Requirements  : Windows CMD, git, Windows PowerShell 5.1
:: Notes         : Scans every branch and tag. "history only" means the file is
::                 no longer in HEAD but still makes every clone bigger. Sizes are
::                 uncompressed. The PowerShell code is embedded below.
:: ============================================================

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo ERROR: Current directory is not a Git repository.
    pause
    exit /b 1
)

set "COUNT=%~1"
if not defined COUNT set "COUNT=20"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

echo.
pause
exit /b %RC%

: end batch / begin PowerShell #>

$count = 0
if (-not [int]::TryParse("$env:COUNT", [ref]$count) -or $count -lt 1) {
    Write-Host 'ERROR: Count must be a positive number.' -ForegroundColor Red
    exit 1
}

function Format-Size([long]$b) {
    if ($b -ge 1MB) { '{0:N1} MB' -f ($b / 1MB) } elseif ($b -ge 1KB) { '{0:N1} KB' -f ($b / 1KB) } else { "$b B" }
}

Write-Host ''
Write-Host 'Scanning history...'
$lines = git rev-list --objects --all | git cat-file '--batch-check=%(objecttype) %(objectname) %(objectsize) %(rest)'

$blobs = foreach ($l in $lines) {
    $p = $l -split ' ', 4
    if ($p[0] -eq 'blob') { [pscustomobject]@{ Sha = $p[1]; Size = [long]$p[2]; Path = $p[3] } }
}
if (-not $blobs) {
    Write-Host 'No files found (the repository has no commits yet).'
    exit 0
}

# Blob IDs in HEAD tell "still in the project" from "only in history".
$inHead = @{}
git ls-tree -r HEAD 2>$null | ForEach-Object { $inHead[($_ -split '\s+')[2]] = $true }

$top = $blobs | Sort-Object Size -Descending | Select-Object -First $count
Write-Host ''
Write-Host ('  {0,10}  {1,-12}  {2}' -f 'Size', 'Where', 'Path')
Write-Host ('  {0,10}  {1,-12}  {2}' -f '----', '-----', '----')
foreach ($b in $top) {
    $where = if ($inHead[$b.Sha]) { 'in HEAD' } else { 'history only' }
    Write-Host ('  {0,10}  {1,-12}  {2}' -f (Format-Size $b.Size), $where, $b.Path)
}
Write-Host ''
Write-Host ('{0} unique file versions in history, {1} total.' -f @($blobs).Count, (Format-Size ($blobs | Measure-Object Size -Sum).Sum))
exit 0
