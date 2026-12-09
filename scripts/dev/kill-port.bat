<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows what is listening on a port and offers to kill it.
:: Usage         : kill-port.bat [port]
::                 Example: kill-port.bat 3000
::                 If no port is provided, prompts for one.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Checks TCP listeners and UDP endpoints. Asks before killing.
::                 Run as Administrator to kill processes owned by other users
::                 or services. The PowerShell code is embedded below.
:: ============================================================

set "PORT=%~1"
if not defined PORT set /p "PORT=Enter port number: "

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

:: Double-clicked (no argument): keep the window open to read the result.
if "%~1"=="" pause
exit /b %RC%

: end batch / begin PowerShell #>

$port = 0
if (-not [int]::TryParse("$env:PORT".Trim(), [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
    Write-Host 'ERROR: Port must be a number from 1 to 65535.' -ForegroundColor Red
    exit 1
}

$rows = @()
$rows += @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
    ForEach-Object { [pscustomobject]@{ Proto = 'TCP'; Address = $_.LocalAddress; ProcessId = $_.OwningProcess } })
$rows += @(Get-NetUDPEndpoint -LocalPort $port -ErrorAction SilentlyContinue |
    ForEach-Object { [pscustomobject]@{ Proto = 'UDP'; Address = $_.LocalAddress; ProcessId = $_.OwningProcess } })

if ($rows.Count -eq 0) {
    Write-Host "Nothing is listening on port $port."
    exit 0
}

Write-Host ''
Write-Host "Listening on port ${port}:"
Write-Host ''
Write-Host ('  {0,-5} {1,-28} {2,-7} {3}' -f 'Proto', 'Address', 'PID', 'Process')
foreach ($r in $rows) {
    $proc = Get-Process -Id $r.ProcessId -ErrorAction SilentlyContinue
    $name = if ($proc) { $proc.ProcessName } else { '?' }
    Write-Host ('  {0,-5} {1,-28} {2,-7} {3}' -f $r.Proto, $r.Address, $r.ProcessId, $name)
}
Write-Host ''

$ids = @($rows | Select-Object -ExpandProperty ProcessId -Unique)
# PID 0 (Idle) and 4 (System) are the kernel; they cannot be killed.
$protected = @($ids | Where-Object { $_ -le 4 })
$ids = @($ids | Where-Object { $_ -gt 4 })
if ($protected.Count -gt 0) {
    Write-Host 'The port is held by the Windows kernel (PID 4, e.g. http.sys or SMB). It cannot be killed.' -ForegroundColor Yellow
}
if ($ids.Count -eq 0) { exit 1 }

$answer = Read-Host "Kill $($ids.Count) process(es)? (Y/N)"
if ($answer -notmatch '^(y|yes)$') {
    Write-Host 'Aborted. Nothing was killed.'
    exit 0
}

$failed = 0
foreach ($id in $ids) {
    try {
        Stop-Process -Id $id -Force -ErrorAction Stop
        Write-Host "Killed PID $id."
    } catch {
        Write-Host "FAILED to kill PID ${id}: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
}
if ($failed -gt 0) {
    Write-Host 'Try running as Administrator.'
    exit 1
}
exit 0
