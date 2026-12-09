<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows a live health snapshot: CPU, memory, disks, battery, network, top processes.
:: Usage         : Run directly. No elevated privileges required.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only and offline (no network calls). For static hardware
::                 and OS details see show-system-info.bat. The PowerShell code
::                 is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"

pause
exit /b 0

: end batch / begin PowerShell #>

$ErrorActionPreference = 'SilentlyContinue'

function Section($title) {
    Write-Host ''
    Write-Host "  [ $title ]" -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
}

# One line with a 20-char usage bar, coloured by how full it is.
function Meter($label, $percent, $detail) {
    $percent = [math]::Max(0, [math]::Min(100, [double]$percent))
    $filled = [int][math]::Round($percent / 5)
    $color = if ($percent -ge 90) { 'Red' } elseif ($percent -ge 70) { 'Yellow' } else { 'Green' }
    Write-Host ('    {0,-10}' -f $label) -NoNewline
    Write-Host ('[' + ('#' * $filled) + ('-' * (20 - $filled)) + ']') -ForegroundColor $color -NoNewline
    Write-Host (' {0,5:N1}%  {1}' -f $percent, $detail)
}

$os = Get-CimInstance Win32_OperatingSystem
$cpu = @(Get-CimInstance Win32_Processor)
$uptime = (Get-Date) - $os.LastBootUpTime

Write-Host ''
Write-Host '  ============================================================' -ForegroundColor DarkCyan
Write-Host "    SYSTEM STATUS  -  $env:COMPUTERNAME  -  $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host '  ============================================================' -ForegroundColor DarkCyan

Section 'SYSTEM'
Write-Host "    OS        $($os.Caption) (build $($os.BuildNumber), $($os.OSArchitecture))"
Write-Host "    User      $env:USERDOMAIN\$env:USERNAME"
Write-Host ('    Uptime    {0}d {1}h {2}m  (booted {3:yyyy-MM-dd HH:mm})' -f $uptime.Days, $uptime.Hours, $uptime.Minutes, $os.LastBootUpTime)

# A reboot left pending by Windows Update or servicing is worth knowing about.
$pending = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or
           (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending')
if ($pending) { Write-Host '    Reboot    PENDING - restart to finish installing updates' -ForegroundColor Yellow }
else { Write-Host '    Reboot    Not required' }

Section 'CPU / MEMORY'
Write-Host "    CPU       $($cpu[0].Name.Trim())"
$cores = ($cpu | Measure-Object NumberOfCores -Sum).Sum
$threads = ($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum
Meter 'Load' ($cpu | Measure-Object LoadPercentage -Average).Average "$cores cores / $threads threads"
# Win32_OperatingSystem reports memory in KB.
$totalKB = $os.TotalVisibleMemorySize
$usedKB = $totalKB - $os.FreePhysicalMemory
Meter 'Memory' ($usedKB / $totalKB * 100) ('{0:N1} / {1:N1} GB' -f ($usedKB / 1MB), ($totalKB / 1MB))
foreach ($gpu in Get-CimInstance Win32_VideoController) { Write-Host "    GPU       $($gpu.Name)" }

Section 'DISKS'
foreach ($d in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3') {
    if (-not $d.Size) { continue }
    $used = $d.Size - $d.FreeSpace
    Meter $d.DeviceID ($used / $d.Size * 100) ('{0:N0} / {1:N0} GB  ({2:N0} GB free)' -f ($used / 1GB), ($d.Size / 1GB), ($d.FreeSpace / 1GB))
}

$battery = Get-CimInstance Win32_Battery | Select-Object -First 1
if ($battery) {
    Section 'BATTERY'
    $state = if ($battery.BatteryStatus -eq 2) { 'on AC power' } else { 'on battery' }
    # Inverted for the meter's colours: a nearly empty battery is the red case.
    $charge = [double]$battery.EstimatedChargeRemaining
    $color = if ($charge -le 15) { 'Red' } elseif ($charge -le 35) { 'Yellow' } else { 'Green' }
    Write-Host '    Charge    ' -NoNewline
    Write-Host "$charge%" -ForegroundColor $color -NoNewline
    Write-Host "  ($state)"
}

Section 'NETWORK'
$adapters = @(Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=true')
if (-not $adapters) { Write-Host '    No connected adapters.' -ForegroundColor Red }
foreach ($a in $adapters) {
    $ip = ($a.IPAddress | Where-Object { $_ -notmatch ':' }) -join ', '
    $gw = if ($a.DefaultIPGateway) { $a.DefaultIPGateway[0] } else { 'none' }
    Write-Host "    $($a.Description)"
    Write-Host "      IP $ip   Gateway $gw   DNS $(($a.DNSServerSearchOrder) -join ', ')"
}

Section 'TOP PROCESSES BY MEMORY'
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 | ForEach-Object {
    Write-Host ('    {0,8:N0} MB   {1}' -f ($_.WorkingSet64 / 1MB), $_.ProcessName)
}
Write-Host ("    {0} processes running" -f @(Get-Process).Count) -ForegroundColor DarkGray

Write-Host ''
Write-Host '  ============================================================' -ForegroundColor DarkCyan
Write-Host ''
