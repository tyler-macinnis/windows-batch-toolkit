<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists the USB devices plugged in right now, with their real product names.
:: Usage         : Run directly.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only. Names come from the device itself, so you see
::                 "Gaming Mouse" instead of "USB Input Device". Hubs are left
::                 out. USB drives are listed with their size.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

function Section($title) {
    Write-Host ''
    Write-Host "  [ $title ]" -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
}
function Prop($id, $key) {
    (Get-PnpDeviceProperty -InstanceId $id -KeyName $key -ErrorAction SilentlyContinue).Data
}

Section 'USB devices'
# One entry per physical device: USB\VID_xxxx&PID_xxxx\<instance> (its interfaces add &MI_xx).
$devices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
    Where-Object { $_.InstanceId -match '^USB\\VID_([0-9A-F]{4})&PID_([0-9A-F]{4})\\' -and $_.FriendlyName -notmatch 'hub' })

$rows = foreach ($d in $devices) {
    $null = $d.InstanceId -match '^USB\\VID_([0-9A-F]{4})&PID_([0-9A-F]{4})\\'
    $name = Prop $d.InstanceId 'DEVPKEY_Device_BusReportedDeviceDesc'
    if (-not $name) { $name = $d.FriendlyName }
    $kind = if ($d.FriendlyName -ne $name) { $d.FriendlyName } else { $d.Class }
    [pscustomobject]@{ Name = $name; Kind = $kind; Id = "$($Matches[1]):$($Matches[2])"; Status = $d.Status }
}
if (-not $rows) { Write-Host '    None.' }
foreach ($r in $rows | Sort-Object Name) {
    $color = if ($r.Status -eq 'OK') { 'Gray' } else { 'Red' }
    Write-Host ('    {0,-32} {1,-30} {2}' -f $r.Name, $r.Kind, $r.Id) -ForegroundColor $color
}

Section 'USB drives'
$disks = @(Get-Disk -ErrorAction SilentlyContinue | Where-Object BusType -eq 'USB')
if ($disks.Count -eq 0) { Write-Host '    None.' }
foreach ($k in $disks) {
    $letters = (Get-Partition -DiskNumber $k.Number -ErrorAction SilentlyContinue | Where-Object DriveLetter | ForEach-Object { "$($_.DriveLetter):" }) -join ' '
    Write-Host ('    {0,-32} {1,10:N1} GB   {2}' -f $k.FriendlyName, ($k.Size / 1GB), $letters)
}

Write-Host ''
Write-Host "  $(@($rows).Count) USB device(s) and $($disks.Count) USB drive(s) connected."
exit 0
