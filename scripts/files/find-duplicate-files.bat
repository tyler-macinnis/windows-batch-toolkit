<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Finds files with identical contents under a folder.
:: Usage         : find-duplicate-files.bat [directory]
::                 If no directory is provided, uses current directory.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only: lists duplicates, never deletes anything. Compares
::                 sizes first, then SHA256 hashes, so only same-size files are
::                 read. Skips empty, hidden and system files.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "TARGET_DIR=%~1"
if not defined TARGET_DIR set "TARGET_DIR=%CD%"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$root = $env:TARGET_DIR
if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    Write-Host "ERROR: Target folder does not exist: $root" -ForegroundColor Red
    exit 1
}
$root = (Resolve-Path -LiteralPath $root).ProviderPath
# Keep the "\" on a drive root: "C:" alone means the current folder on C:.
if ($root.Length -gt 3) { $root = $root.TrimEnd('\') }

function Format-Size([double]$b) {
    if ($b -ge 1GB) { '{0:N2} GB' -f ($b / 1GB) } elseif ($b -ge 1MB) { '{0:N1} MB' -f ($b / 1MB) } elseif ($b -ge 1KB) { '{0:N1} KB' -f ($b / 1KB) } else { "$b bytes" }
}

Write-Host "Scanning $root ..."
$sameSize = Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object Length -gt 0 | Group-Object Length | Where-Object Count -gt 1

$sha = [Security.Cryptography.SHA256]::Create()
function Get-Hash($file) {
    try {
        $stream = [IO.File]::OpenRead($file.FullName)
        try { [BitConverter]::ToString($sha.ComputeHash($stream)) } finally { $stream.Dispose() }
    } catch { $null }  # unreadable files are skipped
}

$sets = foreach ($g in $sameSize) {
    $g.Group |
        Group-Object { Get-Hash $_ } |
        Where-Object { $_.Name -and $_.Count -gt 1 } |
        ForEach-Object { [pscustomobject]@{ Size = [long]$g.Name; Files = $_.Group; Wasted = [long]$g.Name * ($_.Count - 1) } }
}
$sets = @($sets | Sort-Object Wasted -Descending)

if ($sets.Count -eq 0) {
    Write-Host ''
    Write-Host 'No duplicate files found.' -ForegroundColor Green
    exit 0
}

foreach ($s in $sets) {
    Write-Host ''
    Write-Host ('{0} copies, {1} each' -f $s.Files.Count, (Format-Size $s.Size)) -ForegroundColor Yellow
    foreach ($f in $s.Files) { Write-Host ('  ' + $f.FullName.Substring($root.Length).TrimStart('\')) }
}

$total = ($sets | Measure-Object Wasted -Sum).Sum
Write-Host ''
Write-Host ('{0} set{1} of duplicates. Keeping one copy of each would free {2}.' -f $sets.Count, $(if ($sets.Count -eq 1) { '' } else { 's' }), (Format-Size $total)) -ForegroundColor Cyan
exit 0
