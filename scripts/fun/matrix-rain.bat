<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Displays a slow, full-window Matrix-style number rain.
:: Usage         : Run directly. Press any key (or Ctrl+C) to exit.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Fills the whole window and adapts if it is resized.
::                 Colors and cursor are restored on exit. The PowerShell
::                 code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %errorlevel%

: end batch / begin PowerShell #>

if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    Write-Host 'matrix-rain needs an interactive console window.'
    exit 1
}

$frameMs = 70    # delay between frames; higher = slower rain
$rng = New-Object System.Random
$oldCursor = [Console]::CursorVisible
[Console]::TreatControlCAsInput = $true   # Ctrl+C becomes a keypress so cleanup still runs

function Write-Cell($x, $row, $text, $color) {
    [Console]::SetCursorPosition($x, $top + $row)
    [Console]::ForegroundColor = $color
    [Console]::Write($text)
}

try {
    [Console]::BackgroundColor = 'Black'
    [Console]::CursorVisible = $false
    $w = 0; $h = 0; $tick = 0

    while (-not [Console]::KeyAvailable) {
        # (Re)start whenever the window size changes, so the rain always fills it.
        if ([Console]::WindowWidth -ne $w -or [Console]::WindowHeight -ne $h) {
            $w = [Console]::WindowWidth; $h = [Console]::WindowHeight
            [Console]::Clear()
            $top = [Console]::WindowTop
            $cols = $w - 1   # skip the last column: writing there wraps and scrolls the window
            $head = New-Object int[] $cols
            $len = New-Object int[] $cols
            $speed = New-Object int[] $cols
            for ($x = 0; $x -lt $cols; $x++) {
                $head[$x] = -$rng.Next(0, $h)          # stagger start heights
                $len[$x] = $rng.Next(6, [Math]::Max(7, $h))
                $speed[$x] = $rng.Next(1, 5)           # move every 1-4 frames
            }
        }

        for ($x = 0; $x -lt $cols; $x++) {
            if ($tick % $speed[$x] -ne 0) { continue }
            $y = $head[$x]
            $mid = $y - [int]($len[$x] / 2)
            $tail = $y - $len[$x]
            if ($y -ge 0 -and $y -lt $h) { Write-Cell $x $y ($rng.Next(0, 10)) 'Green' }
            if ($mid -ge 0 -and $mid -lt $h) { Write-Cell $x $mid ($rng.Next(0, 10)) 'DarkGreen' }
            if ($tail -ge 0 -and $tail -lt $h) { Write-Cell $x $tail ' ' 'Black' }
            $head[$x]++
            if ($tail -ge $h) {   # whole drop has left the screen: start a new one
                $head[$x] = -$rng.Next(0, $h)
                $len[$x] = $rng.Next(6, [Math]::Max(7, $h))
                $speed[$x] = $rng.Next(1, 5)
            }
        }

        $tick++
        Start-Sleep -Milliseconds $frameMs
    }
    [void][Console]::ReadKey($true)
} finally {
    [Console]::TreatControlCAsInput = $false
    [Console]::ResetColor()
    [Console]::CursorVisible = $oldCursor
    [Console]::Clear()
}
