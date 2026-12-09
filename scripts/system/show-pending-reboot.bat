<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Checks whether Windows is waiting for a restart, and why.
:: Usage         : Run directly. No elevated privileges required.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only. Checks the registry flags left by servicing, Windows
::                 Update, pending file renames and a computer rename. Pending file
::                 renames are often left by installers and are the least reliable sign.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"

pause
exit /b 0

: end batch / begin PowerShell #>

$checks = [ordered]@{}
$checks['Component servicing (CBS)'] = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'
$checks['Windows Update'] = Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'

$sm = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -ErrorAction SilentlyContinue
$checks['Pending file renames'] = [bool]($sm.PendingFileRenameOperations | Where-Object { $_ })

$cn = 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName'
$active = (Get-ItemProperty "$cn\ActiveComputerName" -ErrorAction SilentlyContinue).ComputerName
$next = (Get-ItemProperty "$cn\ComputerName" -ErrorAction SilentlyContinue).ComputerName
$checks['Computer rename'] = [bool]($active -and $next -and $active -ne $next)

Write-Host ''
Write-Host '  Restart checks'
Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
foreach ($k in $checks.Keys) {
    $state = if ($checks[$k]) { 'PENDING' } else { 'no' }
    $color = if ($checks[$k]) { 'Yellow' } else { 'Green' }
    Write-Host ('    {0,-28}' -f $k) -NoNewline
    Write-Host $state -ForegroundColor $color
}

Write-Host ''
if ($checks.Values -contains $true) {
    Write-Host '  Result: a restart is pending.' -ForegroundColor Yellow
} else {
    Write-Host '  Result: no restart pending.' -ForegroundColor Green
}
Write-Host ''
