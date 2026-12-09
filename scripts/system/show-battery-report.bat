@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows battery health and opens the full Windows battery report.
:: Usage         : Run directly.
:: Requirements  : Windows CMD, Windows PowerShell 5.1, a laptop battery
:: Notes         : Runs powercfg /batteryreport. The report is saved to
::                 %TEMP%\battery-report.html and opened in your browser. The
::                 health summary reads the report's English labels, so it is
::                 skipped on other display languages.
:: ============================================================

set "REPORT=%TEMP%\battery-report.html"

powershell -NoProfile -Command "if (-not (Get-CimInstance Win32_Battery)) { exit 1 }"
if errorlevel 1 (
    echo No battery found on this PC.
    exit /b 1
)

powercfg /batteryreport /output "%REPORT%" >nul
if errorlevel 1 (
    echo ERROR: powercfg could not create the battery report.
    exit /b 1
)

echo ==================================================
echo Battery health
echo ==================================================
powershell -NoProfile -Command "$h = Get-Content -Raw -LiteralPath $env:REPORT; $v = @{}; foreach ($m in [regex]::Matches($h, '(DESIGN CAPACITY|FULL CHARGE CAPACITY|CYCLE COUNT)</span></td>\s*<td>([^<]*)<')) { $v[$m.Groups[1].Value] = $m.Groups[2].Value.Trim() }; if ($v.Count -lt 2) { 'Summary not available; see the full report.'; exit }; '  Design capacity:      ' + $v['DESIGN CAPACITY']; '  Full charge capacity: ' + $v['FULL CHARGE CAPACITY']; '  Cycle count:          ' + $v['CYCLE COUNT']; $d = [double]($v['DESIGN CAPACITY'] -replace '\D'); $f = [double]($v['FULL CHARGE CAPACITY'] -replace '\D'); if ($d -gt 0) { '  Health:               {0:N0}%% of original capacity' -f (100 * $f / $d) }"
echo.
echo Full report: %REPORT%
start "" "%REPORT%"
exit /b 0
