<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows your public (internet-facing) IPv4 and IPv6 addresses.
:: Usage         : Run directly.
:: Requirements  : Windows CMD, Windows PowerShell 5.1, internet access
:: Notes         : Asks ipify.org, falling back to icanhazip.com. Those services
::                 see your public IP address (that's how they answer); nothing
::                 else is sent.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Get-PublicIp([string[]]$urls) {
    foreach ($u in $urls) {
        try {
            $ip = "$(Invoke-RestMethod -Uri $u -TimeoutSec 5 -UseBasicParsing)".Trim()
            $parsed = $null
            if ([Net.IPAddress]::TryParse($ip, [ref]$parsed)) { return $ip }
        } catch { }
    }
}

$v4 = Get-PublicIp 'https://api.ipify.org', 'https://ipv4.icanhazip.com'
$v6 = Get-PublicIp 'https://api6.ipify.org', 'https://ipv6.icanhazip.com'

Write-Host ''
Write-Host ('  Public IPv4: {0}' -f $(if ($v4) { $v4 } else { 'none' }))
Write-Host ('  Public IPv6: {0}' -f $(if ($v6) { $v6 } else { 'none' }))

if (-not $v4 -and -not $v6) {
    Write-Host ''
    Write-Host '  ERROR: Could not reach any IP lookup service. Check your internet connection.' -ForegroundColor Red
    exit 1
}
exit 0
