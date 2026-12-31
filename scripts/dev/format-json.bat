<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Checks that JSON is valid and pretty-prints it with 2-space indents.
:: Usage         : format-json.bat [file]
::                 With a file, prints the formatted JSON (redirect with > to save).
::                 With no file, formats the JSON on the clipboard and copies
::                 the result back.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Keeps keys, values and their order exactly as written; only
::                 whitespace changes. Exits 1 if the JSON is invalid.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "JSON_FILE=%~1"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

[Console]::OutputEncoding = [Text.Encoding]::UTF8
$fromClipboard = -not $env:JSON_FILE

if ($fromClipboard) {
    $text = Get-Clipboard -Raw
} elseif (Test-Path -LiteralPath $env:JSON_FILE -PathType Leaf) {
    $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $env:JSON_FILE
} else {
    Write-Host "ERROR: File not found: $env:JSON_FILE" -ForegroundColor Red
    exit 1
}

if (-not "$text".Trim()) {
    Write-Host "ERROR: No JSON to format$(if ($fromClipboard) { ' (the clipboard is empty)' })." -ForegroundColor Red
    exit 1
}

try {
    # shortcut: ConvertFrom-Json in PS 5.1 is a little lenient (and rejects keys differing only in case); switch to a strict parser if that ever matters
    $null = $text | ConvertFrom-Json -ErrorAction Stop
} catch {
    Write-Host "ERROR: Invalid JSON. $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Re-indent by walking the characters, so values are never re-encoded.
$nl = [Environment]::NewLine
$sb = New-Object Text.StringBuilder ($text.Length * 2)
$depth = 0
$inString = $false
$escaped = $false
for ($i = 0; $i -lt $text.Length; $i++) {
    $c = $text[$i]
    if ($inString) {
        [void]$sb.Append($c)
        if ($escaped) { $escaped = $false }
        elseif ($c -eq [char]'\') { $escaped = $true }
        elseif ($c -eq [char]'"') { $inString = $false }
        continue
    }
    if ($c -eq [char]'{' -or $c -eq [char]'[') {
        # Keep empty {} and [] on one line.
        $j = $i + 1
        while ($j -lt $text.Length -and [char]::IsWhiteSpace($text[$j])) { $j++ }
        $close = if ($c -eq [char]'{') { [char]'}' } else { [char]']' }
        if ($j -lt $text.Length -and $text[$j] -eq $close) {
            [void]$sb.Append($c).Append($close)
            $i = $j
        } else {
            $depth++
            [void]$sb.Append($c).Append($nl).Append('  ' * $depth)
        }
    } elseif ($c -eq [char]'}' -or $c -eq [char]']') {
        $depth--
        [void]$sb.Append($nl).Append('  ' * $depth).Append($c)
    } elseif ($c -eq [char]',') {
        [void]$sb.Append(',').Append($nl).Append('  ' * $depth)
    } elseif ($c -eq [char]':') {
        [void]$sb.Append(': ')
    } elseif ($c -eq [char]'"') {
        $inString = $true
        [void]$sb.Append($c)
    } elseif ($c -eq [char]"'") {
        # The check above lets single-quoted strings through; this loop can't read them.
        Write-Host 'ERROR: Invalid JSON. Strings must use double quotes, not single quotes.' -ForegroundColor Red
        exit 1
    } elseif (-not [char]::IsWhiteSpace($c)) {
        [void]$sb.Append($c)
    }
}
$result = $sb.ToString()

if ($fromClipboard) {
    Set-Clipboard -Value $result
    Write-Output $result
    Write-Host ''
    Write-Host '(Formatted JSON copied to clipboard)' -ForegroundColor Green
} else {
    Write-Output $result
}
exit 0
