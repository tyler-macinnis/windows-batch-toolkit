<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows recent blue screens, unexpected shutdowns and app crashes.
:: Usage         : show-crash-history.bat [days]
::                 If no number of days is provided, defaults to 30.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only; reads the System and Application event logs.
::                 Blue screens: event 1001 (BugCheck). Unexpected shutdowns:
::                 events 41 (Kernel-Power) and 6008. App crashes: event 1000.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "DAYS=%~1"
if not defined DAYS set "DAYS=30"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

$days = 0
if (-not [int]::TryParse("$env:DAYS", [ref]$days) -or $days -lt 1) {
    Write-Host 'ERROR: Days must be a positive number.' -ForegroundColor Red
    exit 1
}
$since = (Get-Date).AddDays(-$days)

function Section($title) {
    Write-Host ''
    Write-Host "  [ $title ]" -ForegroundColor Yellow
    Write-Host '  ------------------------------------------------------------' -ForegroundColor DarkGray
}

Section "System crashes and unexpected shutdowns (last $days days)"
$sys = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 41, 1001, 6008; StartTime = $since } -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -ne 1001 -or $_.ProviderName -match 'WER-SystemErrorReporting|BugCheck' })
if ($sys.Count -eq 0) {
    Write-Host '    None.' -ForegroundColor Green
}
foreach ($e in $sys) {
    switch ($e.Id) {
        1001 {
            $code = if ($e.Message -match '0x[0-9a-fA-F]+') { $Matches[0] } else { 'unknown' }
            $what = "Blue screen, stop code $code"
        }
        41 { $what = 'Rebooted without a clean shutdown (Kernel-Power 41)' }
        6008 { $what = 'Previous shutdown was unexpected (6008)' }
    }
    Write-Host ('    {0}  {1}' -f $e.TimeCreated.ToString('yyyy-MM-dd HH:mm'), $what)
}

Section "Application crashes (last $days days)"
$apps = @(Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'Application Error'; Id = 1000; StartTime = $since } -ErrorAction SilentlyContinue)
if ($apps.Count -eq 0) {
    Write-Host '    None.' -ForegroundColor Green
} else {
    Write-Host ('    {0,6}  {1,-16}  {2}' -f 'Count', 'Last crash', 'Application')
    $apps | Group-Object { $_.Properties[0].Value } | Sort-Object Count -Descending | Select-Object -First 15 | ForEach-Object {
        $last = ($_.Group | Sort-Object TimeCreated -Descending | Select-Object -First 1).TimeCreated
        Write-Host ('    {0,6}  {1,-16}  {2}' -f $_.Count, $last.ToString('yyyy-MM-dd HH:mm'), $_.Name)
    }
}
Write-Host ''
exit 0
