<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows a big ticking digital clock drawn in ASCII.
:: Usage         : Run directly. Press any key to exit.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Uses 24-hour time. Redraws in place once per second.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

title ASCII Clock
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
cls
exit /b 0

: end batch / begin PowerShell #>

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

Clear-Host
[Console]::CursorVisible = $false
$quit = $false
try {
    while (-not $quit) {
        $now = Get-Date
        $chars = $now.ToString('HH:mm:ss').ToCharArray()
        [Console]::SetCursorPosition(0, 1)
        for ($r = 0; $r -lt 5; $r++) {
            $row = ($chars | ForEach-Object { $font["$_"][$r] -replace '#', '##' -replace ' ', '  ' }) -join '  '
            Write-Host ('   ' + $row) -ForegroundColor Cyan
        }
        Write-Host ''
        Write-Host ('   ' + $now.ToString('dddd, MMMM d, yyyy').PadRight(40))
        Write-Host ''
        Write-Host '   Press any key to exit.' -ForegroundColor DarkGray

        # Wait for the next whole second, checking for a key press meanwhile.
        $next = $now.Date.AddSeconds([math]::Floor($now.TimeOfDay.TotalSeconds) + 1)
        while (-not $quit -and (Get-Date) -lt $next) {
            if ([Console]::KeyAvailable) { [void][Console]::ReadKey($true); $quit = $true }
            Start-Sleep -Milliseconds 50
        }
    }
} finally {
    [Console]::CursorVisible = $true
}
