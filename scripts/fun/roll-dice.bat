<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Rolls dice written in standard notation, like 2d6+3.
:: Usage         : roll-dice.bat [dice]
::                 Examples:
::                   roll-dice.bat          (one six-sided die)
::                   roll-dice.bat d20
::                   roll-dice.bat 4d6-1
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Up to 100 dice with up to 1000 sides each.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "DICE=%~1"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$expr = "$env:DICE".Trim().ToLower() -replace '\s', ''
if (-not $expr) { $expr = '1d6' }

if ($expr -notmatch '^(\d{0,3})d(\d{1,4})([+-]\d{1,6})?$') {
    Write-Host "ERROR: '$expr' is not dice notation. Try 2d6, d20 or 4d6-1." -ForegroundColor Red
    exit 1
}
$count = if ($Matches[1]) { [int]$Matches[1] } else { 1 }
$sides = [int]$Matches[2]
$bonus = if ($Matches[3]) { [int]$Matches[3] } else { 0 }
if ($count -lt 1 -or $count -gt 100 -or $sides -lt 1 -or $sides -gt 1000) {
    Write-Host 'ERROR: Use 1 to 100 dice with 1 to 1000 sides.' -ForegroundColor Red
    exit 1
}

$rolls = @(1..$count | ForEach-Object { Get-Random -Minimum 1 -Maximum ($sides + 1) })
$total = ($rolls | Measure-Object -Sum).Sum + $bonus

Write-Host ''
Write-Host "  Rolling $expr" -ForegroundColor Cyan
if ($count -gt 1 -or $bonus) {
    $shown = $rolls -join ', '
    if ($bonus) { $shown += ' ({0:+0;-0})' -f $bonus }
    Write-Host "  Rolls: $shown"
}
Write-Host "  Total: $total" -ForegroundColor Green
exit 0
