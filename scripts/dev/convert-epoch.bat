<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Converts Unix timestamps to dates and dates to Unix timestamps.
:: Usage         : convert-epoch.bat [timestamp, date or "now"]
::                 Examples:
::                   convert-epoch.bat 1700000000
::                   convert-epoch.bat 1700000000000
::                   convert-epoch.bat 2023-11-14T22:13:20Z
::                   convert-epoch.bat "2023-11-14 17:13"
::                 With no argument, shows the current time.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Numbers of 12+ digits are read as milliseconds. Dates without
::                 a time zone are read as UTC. The PowerShell code is embedded
::                 below and run from this .bat file.
:: ============================================================

set "VALUE=%*"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$inv = [Globalization.CultureInfo]::InvariantCulture
$v = "$env:VALUE".Trim().Trim('"').Trim()
$n = 0L

try {
    if ($v -eq '' -or $v -eq 'now') {
        $dto = [DateTimeOffset]::UtcNow
    } elseif ([long]::TryParse($v, [ref]$n)) {
        # shortcut: 12+ digits means milliseconds (that many seconds is past year 5138), pass ms explicitly if this guess is ever wrong
        if ([math]::Abs($n) -ge 100000000000) {
            $dto = [DateTimeOffset]::FromUnixTimeMilliseconds($n)
        } else {
            $dto = [DateTimeOffset]::FromUnixTimeSeconds($n)
        }
    } else {
        $dto = [DateTimeOffset]::MinValue
        $styles = [Globalization.DateTimeStyles]::AssumeUniversal
        if (-not [DateTimeOffset]::TryParse($v, [Globalization.CultureInfo]::CurrentCulture, $styles, [ref]$dto)) {
            throw "Not a Unix timestamp or a date I can read: $v"
        }
    }
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Try a number like 1700000000 or a date like 2023-11-14T22:13:20Z.'
    exit 1
}

$utc = $dto.ToUniversalTime()
Write-Host ''
Write-Host ('Unix seconds:  {0}' -f $utc.ToUnixTimeSeconds())
Write-Host ('Unix millis:   {0}' -f $utc.ToUnixTimeMilliseconds())
Write-Host ('UTC:           {0} UTC' -f $utc.ToString('yyyy-MM-dd HH:mm:ss', $inv))
Write-Host ('Local:         {0}' -f $dto.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss zzz', $inv))
Write-Host ('ISO 8601:      {0}' -f $utc.ToString("yyyy-MM-dd'T'HH:mm:ss.fff'Z'", $inv))
exit 0
