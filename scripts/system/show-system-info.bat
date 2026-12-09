<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Displays a static inventory: OS, hardware, memory, graphics, storage, network adapters.
:: Usage         : Run directly. No elevated privileges required.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only inventory of OS, hardware, memory, storage and
::                 network adapters. For live load and usage see
::                 show-system-status.bat. The PowerShell code is embedded
::                 below and run from this .bat file.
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

# Skips rows the machine has no value for (e.g. no serial on a home-built PC).
function Row($label, $value) {
    $value = "$value".Trim()
    if ($value) { Write-Host ('    {0,-16}{1}' -f $label, $value) }
}

$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$board = Get-CimInstance Win32_BaseBoard
$ver = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'

Write-Host ''
Write-Host '  ============================================================' -ForegroundColor DarkCyan
Write-Host "    SYSTEM INFORMATION  -  $env:COMPUTERNAME" -ForegroundColor Cyan
Write-Host '  ============================================================' -ForegroundColor DarkCyan

Section 'IDENTITY'
Row 'Computer' $env:COMPUTERNAME
Row 'User' "$env:USERDOMAIN\$env:USERNAME"
if ($cs.PartOfDomain) { Row 'Domain' $cs.Domain } else { Row 'Workgroup' $cs.Workgroup }

Section 'OPERATING SYSTEM'
Row 'Edition' $os.Caption
Row 'Version' "$($ver.DisplayVersion) (build $($os.BuildNumber).$($ver.UBR))"
Row 'Architecture' $os.OSArchitecture
Row 'Installed' ('{0:yyyy-MM-dd}' -f $os.InstallDate)
Row 'Last boot' ('{0:yyyy-MM-dd HH:mm}' -f $os.LastBootUpTime)
Row 'Owner' $os.RegisteredUser
Row 'System root' $env:SystemRoot
Row 'Temp folder' $env:TEMP

Section 'HARDWARE'
Row 'Manufacturer' $cs.Manufacturer
Row 'Model' $cs.Model
Row 'Serial number' $bios.SerialNumber
Row 'Motherboard' "$($board.Manufacturer) $($board.Product)"
Row 'BIOS' ('{0} ({1:yyyy-MM-dd})' -f $bios.SMBIOSBIOSVersion, $bios.ReleaseDate)

Section 'PROCESSOR'
foreach ($cpu in Get-CimInstance Win32_Processor) {
    Row 'CPU' $cpu.Name
    Row 'Cores' "$($cpu.NumberOfCores) cores / $($cpu.NumberOfLogicalProcessors) threads"
    Row 'Max speed' ('{0:N2} GHz' -f ($cpu.MaxClockSpeed / 1000))
}

Section 'MEMORY'
$dimms = @(Get-CimInstance Win32_PhysicalMemory)
$slots = (Get-CimInstance Win32_PhysicalMemoryArray | Measure-Object MemoryDevices -Sum).Sum
Row 'Installed' ('{0:N0} GB  ({1} of {2} slots used)' -f (($dimms | Measure-Object Capacity -Sum).Sum / 1GB), $dimms.Count, $slots)
foreach ($m in $dimms) {
    Row $m.DeviceLocator ('{0:N0} GB  {1} MHz  {2}' -f ($m.Capacity / 1GB), $m.ConfiguredClockSpeed, "$($m.PartNumber)".Trim())
}

Section 'GRAPHICS'
foreach ($gpu in Get-CimInstance Win32_VideoController) {
    Row 'GPU' $gpu.Name
    Row '  Driver' ('{0} ({1:yyyy-MM-dd})' -f $gpu.DriverVersion, $gpu.DriverDate)
    # Only the adapter driving a display reports a mode.
    if ($gpu.CurrentHorizontalResolution) {
        Row '  Display' "$($gpu.CurrentHorizontalResolution) x $($gpu.CurrentVerticalResolution) @ $($gpu.CurrentRefreshRate) Hz"
    }
}

Section 'STORAGE'
foreach ($d in Get-PhysicalDisk | Sort-Object DeviceId) {
    Row "Disk $($d.DeviceId)" ('{0}  {1:N0} GB  {2} {3}  {4}' -f $d.FriendlyName, ($d.Size / 1GB), $d.BusType, $d.MediaType, $d.HealthStatus)
}
foreach ($v in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3') {
    Row "Volume $($v.DeviceID)" ('{0:N0} GB  {1}  {2}' -f ($v.Size / 1GB), $v.FileSystem, $v.VolumeName)
}

Section 'NETWORK ADAPTERS'
foreach ($n in Get-CimInstance Win32_NetworkAdapter -Filter 'PhysicalAdapter=true') {
    if (-not $n.MACAddress) { continue }   # VPN tunnel drivers, not real hardware
    # NetConnectionStatus 2 = connected; Speed is only meaningful then.
    $link = if ($n.NetConnectionStatus -eq 2) { 'connected, {0:N0} Mbps' -f ($n.Speed / 1e6) } else { 'not connected' }
    Write-Host "    $($n.Name)"
    Write-Host "      MAC $($n.MACAddress)   $link"
}

Write-Host ''
Write-Host '  ============================================================' -ForegroundColor DarkCyan
Write-Host ''
