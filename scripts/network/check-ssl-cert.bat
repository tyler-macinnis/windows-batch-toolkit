<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows a website's TLS certificate: who issued it, when it expires, and whether it is trusted.
:: Usage         : check-ssl-cert.bat [host[:port] or URL]
::                 Examples:
::                   check-ssl-cert.bat example.com
::                   check-ssl-cert.bat https://example.com/some/page
::                   check-ssl-cert.bat mail.example.com:993
::                 With no argument, asks for a host. Port defaults to 443.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Connects even when the certificate is invalid, so you can see
::                 what is wrong with it. Exits 1 if the certificate is expired,
::                 untrusted or for another name.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "TARGET=%~1"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

:: Double-clicked (no argument): keep the window open to read the result.
if "%~1"=="" pause
exit /b %RC%

: end batch / begin PowerShell #>

$t = "$env:TARGET".Trim().Trim('"').Trim()
if (-not $t) { $t = "$(Read-Host 'Host (example.com or example.com:8443)')".Trim() }

# Accept a URL: drop the scheme, path and any user info.
$t = $t -replace '^[a-z][a-z0-9+.-]*://', '' -replace '[/?#].*$', '' -replace '^.*@', ''
$port = 443L
if ($t -match '^(.+):(\d+)$') {
    $t = $Matches[1]
    if (-not [long]::TryParse($Matches[2], [ref]$port)) { $port = 0 }
}
if (-not $t) {
    Write-Host 'ERROR: No host given.' -ForegroundColor Red
    exit 1
}
if ($port -lt 1 -or $port -gt 65535) {
    Write-Host 'ERROR: Port must be from 1 to 65535.' -ForegroundColor Red
    exit 1
}

$tcp = New-Object Net.Sockets.TcpClient
try {
    $connect = $tcp.ConnectAsync($t, [int]$port)
    if (-not $connect.Wait(5000)) { throw "No answer from ${t}:$port within 5 seconds." }

    $state = @{ Errors = 'None' }
    # Accept any certificate so we can report on it, but remember what Windows thought of it.
    $callback = { param($src, $cert, $chain, $errors) $state.Errors = $errors; $true }
    $ssl = New-Object Net.Security.SslStream($tcp.GetStream(), $false, $callback)
    $ssl.AuthenticateAsClient($t)
    $cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2 $ssl.RemoteCertificate
} catch {
    $msg = $_.Exception.GetBaseException().Message
    Write-Host "ERROR: Could not get a certificate from ${t}:$port. $msg" -ForegroundColor Red
    exit 1
} finally {
    $tcp.Close()
}

$now = Get-Date
$daysLeft = [math]::Floor(($cert.NotAfter - $now).TotalDays)
$san = $cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.17' } | ForEach-Object { $_.Format($false) }

Write-Host ''
Write-Host "  ${t}:$port" -ForegroundColor Cyan
Write-Host ('  Subject:     {0}' -f $cert.GetNameInfo('SimpleName', $false))
if ($san) { Write-Host ('  Also valid:  {0}' -f (($san -replace 'DNS Name=', '') -replace ', ', ' ')) }
Write-Host ('  Issuer:      {0}' -f $cert.GetNameInfo('SimpleName', $true))
Write-Host ('  Valid from:  {0}' -f $cert.NotBefore.ToString('yyyy-MM-dd HH:mm'))
Write-Host ('  Expires:     {0}' -f $cert.NotAfter.ToString('yyyy-MM-dd HH:mm'))
Write-Host ('  TLS version: {0}' -f $ssl.SslProtocol)

$bad = $false
Write-Host '  Days left:   ' -NoNewline
if ($daysLeft -lt 0) {
    Write-Host "EXPIRED $(-$daysLeft) day(s) ago" -ForegroundColor Red; $bad = $true
} elseif ($daysLeft -lt 14) {
    Write-Host $daysLeft -ForegroundColor Yellow
} else {
    Write-Host $daysLeft -ForegroundColor Green
}

Write-Host '  Trusted:     ' -NoNewline
if ("$($state.Errors)" -eq 'None') {
    Write-Host 'Yes, by Windows, and it matches the host name' -ForegroundColor Green
} else {
    $why = @()
    if ("$($state.Errors)" -match 'NameMismatch') { $why += 'it is for a different host name' }
    if ("$($state.Errors)" -match 'ChainErrors') { $why += 'Windows does not trust the issuer, or the chain is broken or expired' }
    if ("$($state.Errors)" -match 'NotAvailable') { $why += 'the server sent no certificate' }
    Write-Host ('No: ' + ($why -join '; ')) -ForegroundColor Red
    $bad = $true
}

if ($bad) { exit 1 }
exit 0
