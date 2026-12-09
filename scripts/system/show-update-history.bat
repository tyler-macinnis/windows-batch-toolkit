<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows recent Windows Update installs and whether each succeeded.
:: Usage         : show-update-history.bat [count]
::                 If no count is provided, defaults to 25 updates.
:: Requirements  : Windows CMD, Windows PowerShell 5.1
:: Notes         : Read-only; uses the Windows Update history (more complete than
::                 Get-HotFix). Defender definition updates are hidden because
::                 they arrive several times a day. The PowerShell code is
::                 embedded below and run from this .bat file.
:: ============================================================

set "COUNT=%~1"
if not defined COUNT set "COUNT=25"

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

$count = 0
if (-not [int]::TryParse("$env:COUNT", [ref]$count) -or $count -lt 1) {
    Write-Host 'ERROR: Count must be a positive number.' -ForegroundColor Red
    exit 1
}

try {
    $searcher = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
    $total = $searcher.GetTotalHistoryCount()
    $history = if ($total -gt 0) { @($searcher.QueryHistory(0, $total)) } else { @() }
} catch {
    Write-Host "ERROR: Could not read Windows Update history: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

$result = @{ 0 = 'Not started'; 1 = 'In progress'; 2 = 'Succeeded'; 3 = 'With errors'; 4 = 'FAILED'; 5 = 'Aborted' }
$definitions = 'Security Intelligence Update|Definition Update'
$entries = @($history | Where-Object { $_.Title })
$shown = @($entries | Where-Object { $_.Title -notmatch $definitions } | Sort-Object Date -Descending | Select-Object -First $count)
$hidden = @($entries | Where-Object { $_.Title -match $definitions }).Count

Write-Host ''
Write-Host ('  {0,-16}  {1,-12}  {2}' -f 'Date', 'Result', 'Update')
Write-Host ('  {0,-16}  {1,-12}  {2}' -f '----', '------', '------')
foreach ($u in $shown) {
    $r = $result[[int]$u.ResultCode]
    if ($u.Operation -eq 2) { $r = "Removed: $r" }
    $color = if ($u.ResultCode -ge 3) { 'Red' } else { 'Gray' }
    Write-Host ('  {0,-16}  {1,-12}  {2}' -f $u.Date.ToLocalTime().ToString('yyyy-MM-dd HH:mm'), $r, $u.Title) -ForegroundColor $color
}
Write-Host ''
Write-Host ("  Showing {0} of {1} updates ({2} Defender definition updates hidden)." -f $shown.Count, ($entries.Count - $hidden), $hidden)
Write-Host ''
exit 0
