<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Generates a strong random password and copies it to clipboard.
:: Usage         : generate-password.bat [length]
::                 Length is 8 to 128. Defaults to 20.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Uses the cryptographic random number generator, not %RANDOM%.
::                 Always has upper case, lower case, a digit and a symbol.
::                 Symbols skip characters that break CMD (! % ^ & | < > and quotes).
:: ============================================================

set "LEN=%~1"
if not defined LEN set "LEN=20"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$len = 0
if (-not [int]::TryParse("$env:LEN", [ref]$len) -or $len -lt 8 -or $len -gt 128) {
    Write-Host 'ERROR: Length must be a number between 8 and 128.' -ForegroundColor Red
    exit 1
}

$sets = @('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz', '0123456789', '#$*+-.=?@_~')
$all = -join $sets
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$buf = New-Object byte[] 1

function Get-RandomIndex([int]$n) {
    # Throw away bytes past the last full multiple of $n so every character is equally likely.
    $limit = 256 - (256 % $n)
    do { $rng.GetBytes($buf) } while ($buf[0] -ge $limit)
    return $buf[0] % $n
}

# Redraw until every character class appears (rejection keeps the result uniform).
do {
    $pw = -join (1..$len | ForEach-Object { $all[(Get-RandomIndex $all.Length)] })
    $missing = @($sets | Where-Object { $pw.IndexOfAny($_.ToCharArray()) -lt 0 })
} while ($missing.Count -gt 0)

Write-Host $pw
Set-Clipboard -Value $pw
Write-Host ''
Write-Host "($len characters, copied to clipboard)"
exit 0
