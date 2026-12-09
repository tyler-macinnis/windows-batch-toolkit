<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Creates a System Restore point with a name you choose.
:: Usage         : Run as Administrator.
::                 create-restore-point.bat ["name"]
::                 With no name, asks for one (Enter for a default name).
:: Requirements  : Windows CMD, Windows PowerShell 5.1, Administrator privileges
:: Notes         : System Protection must be on for the system drive. Windows
::                 skips a new point if one was made in the last 24 hours; the
::                 script tells you when that happens.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

net session >nul 2>&1
if errorlevel 1 (
    echo ERROR: Run as Administrator.
    pause
    exit /b 1
)

set "DESC=%~1"
if not defined DESC set /p "DESC=Restore point name (Enter for 'Manual restore point'): "
if not defined DESC set "DESC=Manual restore point"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

function Get-NewestPoint {
    Get-ComputerRestorePoint -ErrorAction SilentlyContinue | Sort-Object SequenceNumber | Select-Object -Last 1
}
function Format-PointTime($p) {
    [Management.ManagementDateTimeConverter]::ToDateTime($p.CreationTime).ToString('yyyy-MM-dd HH:mm')
}

$before = Get-NewestPoint
Write-Host ''
Write-Host "Creating restore point '$env:DESC'. This can take a minute..."

try {
    Checkpoint-Computer -Description $env:DESC -RestorePointType MODIFY_SETTINGS -ErrorAction Stop -WarningAction SilentlyContinue
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Check that System Protection is on: System Properties > System Protection > Configure.'
    exit 1
}

$after = Get-NewestPoint
if (-not $after -or ($before -and $after.SequenceNumber -eq $before.SequenceNumber)) {
    Write-Host ''
    Write-Host 'Windows did not create a new restore point.' -ForegroundColor Yellow
    if ($before) {
        Write-Host ("It allows one every 24 hours, and the newest is from {0}: {1}" -f (Format-PointTime $before), $before.Description)
    }
    exit 1
}

Write-Host ''
Write-Host ("Created restore point #{0} at {1}: {2}" -f $after.SequenceNumber, (Format-PointTime $after), $after.Description) -ForegroundColor Green
exit 0
