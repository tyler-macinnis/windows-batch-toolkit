<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Lists folders that contain no files, and can delete them.
:: Usage         : find-empty-folders.bat [directory] [delete]
::                 If no directory is provided, uses current directory.
::                 Add "delete" to remove the folders after you confirm.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : A folder counts as empty when nothing inside it, at any depth,
::                 is a file (hidden files count as files). Folders it can't read,
::                 links and junctions are never treated as empty. Deleting only
::                 removes folders that are still empty at that moment.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "TARGET_DIR=%~1"
if not defined TARGET_DIR set "TARGET_DIR=%CD%"
set "MODE=%~2"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
exit /b %ERRORLEVEL%

: end batch / begin PowerShell #>

$root = $env:TARGET_DIR
if ($env:MODE -and $env:MODE -ne 'delete') {
    Write-Host "ERROR: Unknown option '$env:MODE'. Use: delete" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    Write-Host "ERROR: Target folder does not exist: $root" -ForegroundColor Red
    exit 1
}
$root = (Resolve-Path -LiteralPath $root).ProviderPath
# Keep the "\" on a drive root: "C:" alone means the current folder on C:.
if ($root.Length -gt 3) { $root = $root.TrimEnd('\') }

$items = @(Get-ChildItem -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue -ErrorVariable scanErrors)

# Mark every folder that holds a file, a link, or something unreadable, plus all its parents.
$keep = New-Object 'Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
function Keep([string]$path) {
    while ($path -and $path.Length -gt $root.Length -and $keep.Add($path)) {
        $path = [IO.Path]::GetDirectoryName($path)
    }
}
foreach ($i in $items) {
    if (-not $i.PSIsContainer) { Keep $i.DirectoryName }
    elseif ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { Keep $i.FullName }
}
foreach ($e in $scanErrors) { if ($e.TargetObject) { Keep "$($e.TargetObject)" } }

# PowerShell 5.1 recurses through junctions; never touch anything reached through one.
$links = @($items | Where-Object { $_.PSIsContainer -and ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } | ForEach-Object { $_.FullName + '\' })
$empty = @($items | Where-Object {
    $p = $_.FullName
    $_.PSIsContainer -and -not $keep.Contains($p) -and -not ($links | Where-Object { $p.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) })
})
# Show only the top empty folder of each empty tree.
$tops = @($empty | Where-Object { $keep.Contains($_.Parent.FullName) -or $_.Parent.FullName -eq $root } | Sort-Object FullName)

if ($tops.Count -eq 0) {
    Write-Host 'No empty folders found.' -ForegroundColor Green
    exit 0
}

foreach ($d in $tops) { Write-Host ('  ' + $d.FullName.Substring($root.Length).TrimStart('\')) }
Write-Host ''
$noun = if ($tops.Count -eq 1) { 'folder' } else { 'folders' }
Write-Host "$($tops.Count) empty $noun found in $root" -ForegroundColor Cyan

if ($env:MODE -ne 'delete') { exit 0 }

Write-Host ''
Write-Host "Delete these $($tops.Count) $noun (and the empty folders inside them)? [y/N] " -NoNewline
$answer = [Console]::ReadLine()
if ("$answer".Trim() -notmatch '^(y|yes)$') {
    Write-Host 'Nothing deleted.'
    exit 0
}

# Deepest first, and non-recursive: a folder that gained a file since the scan fails to delete.
$deleted = 0; $failed = 0
foreach ($d in $empty | Sort-Object { $_.FullName.Length } -Descending) {
    try { [IO.Directory]::Delete($d.FullName); $deleted++ } catch { $failed++ }
}
Write-Host "Deleted $deleted folder(s)." -ForegroundColor Green
if ($failed) {
    Write-Host "$failed folder(s) could not be deleted (no longer empty, or in use)." -ForegroundColor Yellow
    exit 1
}
exit 0
