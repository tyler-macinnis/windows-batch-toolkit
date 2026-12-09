<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows whether Microsoft Defender is protecting this PC and how fresh its definitions are.
:: Usage         : Run directly.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only. If another antivirus is in charge, Defender may
::                 be off on purpose; the last section lists every antivirus
::                 registered with Windows.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

$problems = 0
function Show($label, $value, [bool]$ok = $true) {
    $color = if ($ok) { 'Green' } else { $script:problems++; 'Red' }
    Write-Host ('    {0,-26}' -f $label) -NoNewline
    Write-Host $value -ForegroundColor $color
}
function Section($title) {
    Write-Host ''
    Write-Host "  [ $title ]" -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
}
function When($date) {
    if (-not $date) { return 'never' }
    $days = [int]((Get-Date) - $date).TotalDays
    '{0}  ({1} day{2} ago)' -f $date.ToString('yyyy-MM-dd HH:mm'), $days, $(if ($days -eq 1) { '' } else { 's' })
}

Section 'Microsoft Defender'
try {
    $s = Get-MpComputerStatus -ErrorAction Stop
    Show 'Antivirus:'            $(if ($s.AntivirusEnabled) { 'On' } else { 'Off' }) $s.AntivirusEnabled
    Show 'Real-time protection:' $(if ($s.RealTimeProtectionEnabled) { 'On' } else { 'Off' }) $s.RealTimeProtectionEnabled
    Show 'Tamper protection:'    $(if ($s.IsTamperProtected) { 'On' } else { 'Off' }) $s.IsTamperProtected

    Section 'Definitions'
    Show 'Version:'      $s.AntivirusSignatureVersion
    Show 'Last updated:' (When $s.AntivirusSignatureLastUpdated) ($s.AntivirusSignatureAge -le 3)
    Show 'Engine:'       $s.AMEngineVersion

    Section 'Scans'
    Show 'Last quick scan:' (When $s.QuickScanEndTime) ($null -ne $s.QuickScanEndTime)
    Show 'Last full scan:'  (When $s.FullScanEndTime)
} catch {
    Write-Host "    Defender status is not available: $($_.Exception.Message)" -ForegroundColor Yellow
    $problems++
}

Section 'Threats found in the last 30 days'
try {
    $since = (Get-Date).AddDays(-30)
    $threats = @(Get-MpThreatDetection -ErrorAction Stop | Where-Object { $_.InitialDetectionTime -ge $since })
    if ($threats.Count -eq 0) { Write-Host '    None.' -ForegroundColor Green }
    foreach ($t in $threats) {
        $name = (Get-MpThreat -ThreatID $t.ThreatID -ErrorAction SilentlyContinue).ThreatName
        Write-Host ('    {0}  {1}' -f $t.InitialDetectionTime.ToString('yyyy-MM-dd HH:mm'), $(if ($name) { $name } else { "Threat ID $($t.ThreatID)" }))
    }
} catch {
    Write-Host '    Not available (try running as Administrator).' -ForegroundColor DarkGray
}

Section 'Antivirus registered with Windows'
$av = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue)
if ($av.Count -eq 0) { Write-Host '    None reported.' }
foreach ($p in $av) { Write-Host "    $($p.displayName)" }

Write-Host ''
if ($problems -eq 0) {
    Write-Host '  Overall: protected.' -ForegroundColor Green
} else {
    Write-Host "  Overall: $problems item(s) need attention (shown in red)." -ForegroundColor Red
}
exit 0
