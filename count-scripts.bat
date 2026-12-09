<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Counts the toolkit's scripts per category and checks the README total.
:: Usage         : count-scripts.bat          Show counts; fails if README is out of date.
::                 count-scripts.bat update   Also rewrite the total in README.md.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Counts .bat files under scripts\, except scripts\templates.
::                 Run "update" after adding or removing a script.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "MODE=%~1"
if /i not "%MODE%"=="" if /i not "%MODE%"=="update" (
    echo Unknown option: %MODE%
    echo Usage: count-scripts.bat [update]
    exit /b 1
)

set "ROOT=%~dp0"
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$scripts = Join-Path $env:ROOT 'scripts'
$readme = Join-Path $env:ROOT 'README.md'

$groups = Get-ChildItem -LiteralPath $scripts -Directory | Where-Object { $_.Name -ne 'templates' } | ForEach-Object {
    [pscustomobject]@{ Category = $_.Name; Count = @(Get-ChildItem -LiteralPath $_.FullName -Recurse -Filter *.bat).Count }
} | Where-Object { $_.Count -gt 0 } | Sort-Object Count -Descending

$total = ($groups | Measure-Object Count -Sum).Sum
Write-Host ''
foreach ($g in $groups) { Write-Host ('  {0,-10} {1,4}' -f $g.Category, $g.Count) }
Write-Host '  ---------------'
Write-Host ('  {0,-10} {1,4}' -f 'total', $total)
Write-Host ''

# The README line looks like: **81 scripts** in 6 categories.
$pattern = '\*\*\d+ scripts\*\* in \d+ categories'
$line = "**$total scripts** in $(@($groups).Count) categories"
$text = [IO.File]::ReadAllText($readme)
if ($text -notmatch $pattern) {
    Write-Host 'ERROR: README.md has no "**N scripts** in N categories" line to check.' -ForegroundColor Red
    exit 1
}
if ($Matches[0] -eq $line) {
    Write-Host 'README total is up to date.'
    exit 0
}
if ($env:MODE -eq 'update') {
    $text = [regex]::Replace($text, $pattern, $line)
    [IO.File]::WriteAllText($readme, $text, (New-Object Text.UTF8Encoding $false))
    Write-Host "README total updated: $line"
    exit 0
}
Write-Host "README total is out of date: it says $($Matches[0]), should be $line." -ForegroundColor Yellow
Write-Host 'Run: count-scripts.bat update'
exit 1
