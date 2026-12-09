<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows recent boots, how each previous session ended, and how long boots took.
:: Usage         : show-boot-history.bat [count]
::                 If no count is provided, shows the last 10 boots.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only; reads the System event log (events 12, 13, 41).
::                 Boot durations come from the Diagnostics-Performance log,
::                 which Windows only lets Administrators read. Waking from
::                 sleep, hibernate or Fast Startup is not a full boot and is
::                 not listed.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "COUNT=%~1"
if not defined COUNT set "COUNT=10"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

$count = 0
if (-not [int]::TryParse("$env:COUNT", [ref]$count) -or $count -lt 1) {
    Write-Host 'ERROR: Count must be a positive number.' -ForegroundColor Red
    exit 1
}

$os = Get-CimInstance Win32_OperatingSystem
$up = (Get-Date) - $os.LastBootUpTime
Write-Host ''
Write-Host ('  Last boot: {0}   Up for {1}d {2}h {3}m' -f $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm'), $up.Days, $up.Hours, $up.Minutes) -ForegroundColor Cyan

# 12 = OS started, 13 = OS shut down cleanly, 41 = rebooted without a clean shutdown.
$events = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 12, 13, 41 } -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -match $(if ($_.Id -eq 41) { 'Kernel-Power' } else { 'Kernel-General' }) } |
    Sort-Object TimeCreated)
$boots = @($events | Where-Object Id -eq 12)

# Boot durations (Administrators only): event 100 is logged a few minutes after each boot.
$perf = @()
$perfNote = ''
try {
    $perf = @(Get-WinEvent -LogName 'Microsoft-Windows-Diagnostics-Performance/Operational' -FilterXPath '*[System[EventID=100]]' -ErrorAction Stop)
} catch {
    $perfNote = 'Boot durations need Administrator rights.'
}

Write-Host ''
Write-Host ('  {0,-17} {1,-12} {2}' -f 'Booted', 'Boot took', 'Previous session ended') -ForegroundColor Yellow
Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray

$shown = 0
for ($i = $boots.Count - 1; $i -ge 0 -and $shown -lt $count; $i--) {
    $boot = $boots[$i].TimeCreated
    $prev = if ($i -gt 0) { $boots[$i - 1].TimeCreated } else { [datetime]::MinValue }
    $next = if ($i -lt $boots.Count - 1) { $boots[$i + 1].TimeCreated } else { [datetime]::MaxValue }

    # A clean shutdown logs 13 before this boot; a crash is reported by a 41 logged during this boot.
    $cleanEnd = $events | Where-Object { $_.Id -eq 13 -and $_.TimeCreated -gt $prev -and $_.TimeCreated -le $boot }
    $crashEnd = $events | Where-Object { $_.Id -eq 41 -and $_.TimeCreated -ge $boot -and $_.TimeCreated -lt $next }
    $ended = if ($crashEnd) { 'unexpectedly (crash or power loss)' }
             elseif ($cleanEnd) { 'with a normal shutdown or restart' }
             elseif ($i -eq 0) { '(older than the event log)' }
             else { 'unknown' }

    $took = '-'
    $p = $perf | Where-Object { $_.TimeCreated -ge $boot -and $_.TimeCreated -le $boot.AddHours(1) } | Select-Object -Last 1
    if ($p) {
        $ms = ([xml]$p.ToXml()).Event.EventData.Data | Where-Object Name -eq 'BootTime' | ForEach-Object { [double]$_.'#text' }
        if ($ms) { $took = '{0:N0} s' -f ($ms / 1000) }
    }

    $color = if ($ended -like 'unexpectedly*') { 'Red' } else { 'Gray' }
    Write-Host ('  {0,-17} {1,-12} {2}' -f $boot.ToString('yyyy-MM-dd HH:mm'), $took, $ended) -ForegroundColor $color
    $shown++
}

Write-Host ''
Write-Host "  $shown boot(s) shown."
if ($perfNote) { Write-Host "  $perfNote" -ForegroundColor DarkGray }
exit 0
