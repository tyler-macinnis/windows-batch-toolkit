<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Counts down in big ASCII digits, then beeps.
:: Usage         : countdown-timer.bat [time] ["message"]
::                 Time is minutes (5), seconds (90s) or minutes:seconds (2:30).
::                 Examples:
::                   countdown-timer.bat 25 "Take a break"
::                   countdown-timer.bat 90s
::                 With no time, asks for one.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Press any key to stop early. Timing follows the clock, so it
::                 doesn't drift. Longest timer: 99 hours.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

title Countdown Timer
set "DURATION=%~1"
set "MESSAGE=%~2"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

:: Double-clicked (no argument): keep the window open to read the result.
if "%~1"=="" pause
exit /b %RC%

: end batch / begin PowerShell #>

$d = "$env:DURATION".Trim()
if (-not $d) { $d = "$(Read-Host 'Minutes (or 90s, or 2:30)')".Trim() }

if ($d -match '^(\d{1,4})$') { $total = [int]$Matches[1] * 60 }
elseif ($d -match '^(\d{1,6})s$') { $total = [int]$Matches[1] }
elseif ($d -match '^(\d{1,4}):([0-5]\d)$') { $total = [int]$Matches[1] * 60 + [int]$Matches[2] }
else { $total = -1 }
if ($total -lt 1 -or $total -ge 100 * 3600) {
    Write-Host 'ERROR: Give a time like 5 (minutes), 90s (seconds) or 2:30, up to 99 hours.' -ForegroundColor Red
    exit 1
}

# 3x5 font, widened to 6x5 when drawn.
$font = @{
    '0' = '###', '# #', '# #', '# #', '###'
    '1' = '  #', '  #', '  #', '  #', '  #'
    '2' = '###', '  #', '###', '#  ', '###'
    '3' = '###', '  #', '###', '  #', '###'
    '4' = '# #', '# #', '###', '  #', '  #'
    '5' = '###', '#  ', '###', '  #', '###'
    '6' = '###', '#  ', '###', '# #', '###'
    '7' = '###', '  #', '  #', '  #', '  #'
    '8' = '###', '# #', '###', '# #', '###'
    '9' = '###', '# #', '###', '  #', '###'
    ':' = ' ', '#', ' ', '#', ' '
}
function Format-Left([int]$s) {
    if ($s -ge 3600) { '{0}:{1:00}:{2:00}' -f [math]::Floor($s / 3600), ([math]::Floor($s / 60) % 60), ($s % 60) }
    else { '{0:00}:{1:00}' -f [math]::Floor($s / 60), ($s % 60) }
}

# Only draw and read keys when attached to a real console (not piped or redirected).
$live = -not [Console]::IsOutputRedirected
$keys = $live -and -not [Console]::IsInputRedirected
$end = (Get-Date).AddSeconds($total)
$stopped = $false

if ($live) { Clear-Host; [Console]::CursorVisible = $false }
try {
    while ($true) {
        $left = [math]::Ceiling(($end - (Get-Date)).TotalSeconds)
        if ($left -lt 0) { $left = 0 }
        if ($live) {
            [Console]::SetCursorPosition(0, 1)
            $chars = (Format-Left $left).ToCharArray()
            $color = if ($left -le 10) { 'Red' } elseif ($left -le 60) { 'Yellow' } else { 'Cyan' }
            for ($r = 0; $r -lt 5; $r++) {
                $row = ($chars | ForEach-Object { $font["$_"][$r] -replace '#', '##' -replace ' ', '  ' }) -join '  '
                Write-Host ('   ' + $row).PadRight(80) -ForegroundColor $color
            }
            Write-Host ''
            if ($env:MESSAGE) { Write-Host ('   ' + $env:MESSAGE) }
            if ($keys) { Write-Host '   Press any key to stop.' -ForegroundColor DarkGray }
        }
        if ($left -le 0) { break }

        # Sleep until the next whole second remaining, checking for a key meanwhile.
        $next = $end.AddSeconds(-($left - 1))
        while ((Get-Date) -lt $next) {
            if ($keys -and [Console]::KeyAvailable) { [void][Console]::ReadKey($true); $stopped = $true; break }
            Start-Sleep -Milliseconds 50
        }
        if ($stopped) { break }
    }
} finally {
    if ($live) { [Console]::CursorVisible = $true }
}

Write-Host ''
if ($stopped) {
    Write-Host '   Stopped early.' -ForegroundColor Yellow
    exit 1
}
Write-Host "   Time's up!$(if ($env:MESSAGE) { ' ' + $env:MESSAGE })" -ForegroundColor Green
foreach ($i in 1..3) {
    try { [Console]::Beep(880, 300) } catch { }
    Start-Sleep -Milliseconds 150
}
exit 0
