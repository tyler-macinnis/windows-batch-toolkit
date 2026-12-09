<# : batch portion
@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Shows each monitor's name, resolution, refresh rate and scaling.
:: Usage         : Run directly.
:: Requirements  : Windows CMD, Windows PowerShell 5.1, Windows 10 1703 or later
:: Notes         : Read-only. Monitor names come from the monitor's own EDID
::                 data; if a monitor doesn't report one, Windows' generic name
::                 is shown instead.
::                 The PowerShell code is embedded below and run from this .bat file.
:: ============================================================

set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -LiteralPath $env:SELF)"
set "RC=%ERRORLEVEL%"

pause
exit /b %RC%

: end batch / begin PowerShell #>

Add-Type @'
using System;
using System.Runtime.InteropServices;

public static class Displays {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DISPLAY_DEVICE {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string DeviceName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceString;
        public int StateFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceID;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string DeviceKey;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields;
        public int dmPositionX, dmPositionY;
        public int dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2;
        public int dmPanningWidth, dmPanningHeight;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct POINT { public int X, Y; }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool EnumDisplayDevices(string device, int index, ref DISPLAY_DEVICE dd, int flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool EnumDisplaySettings(string device, int mode, ref DEVMODE dm);
    [DllImport("user32.dll")]
    public static extern IntPtr MonitorFromPoint(POINT pt, int flags);
    [DllImport("user32.dll")]
    public static extern bool SetProcessDpiAwarenessContext(IntPtr value);
    [DllImport("shcore.dll")]
    public static extern int GetDpiForMonitor(IntPtr monitor, int type, out uint dpiX, out uint dpiY);

    public static DISPLAY_DEVICE NewDevice() {
        DISPLAY_DEVICE d = new DISPLAY_DEVICE();
        d.cb = Marshal.SizeOf(d);
        return d;
    }
    public static DEVMODE NewMode() {
        DEVMODE m = new DEVMODE();
        m.dmSize = (short)Marshal.SizeOf(m);
        return m;
    }
    public static uint Dpi(int x, int y) {
        POINT p; p.X = x; p.Y = y;
        uint dx, dy;
        return GetDpiForMonitor(MonitorFromPoint(p, 2), 0, out dx, out dy) == 0 ? dx : 0;
    }
}
'@

# Per-monitor DPI aware, so Windows reports each monitor's real scaling (-4 = PER_MONITOR_AWARE_V2).
[void][Displays]::SetProcessDpiAwarenessContext([IntPtr]-4)

# EDID names, keyed by the monitor's device instance path (DISPLAY\<model>\<instance>).
$edidNames = @{}
foreach ($m in Get-CimInstance -Namespace root/wmi -ClassName WmiMonitorID -ErrorAction SilentlyContinue) {
    $name = -join ($m.UserFriendlyName | Where-Object { $_ } | ForEach-Object { [char]$_ })
    if ($name) { $edidNames[($m.InstanceName -replace '_\d+$', '').ToUpper()] = $name }
}

$ATTACHED = 1; $PRIMARY = 4; $CURRENT = -1; $INTERFACE_NAME = 1
$rows = @()
for ($i = 0; ; $i++) {
    $adapter = [Displays]::NewDevice()
    # PowerShell turns $null into "" for string arguments; [NullString] passes a real null.
    if (-not [Displays]::EnumDisplayDevices([NullString]::Value, $i, [ref]$adapter, 0)) { break }
    if (-not ($adapter.StateFlags -band $ATTACHED)) { continue }

    $mode = [Displays]::NewMode()
    if (-not [Displays]::EnumDisplaySettings($adapter.DeviceName, $CURRENT, [ref]$mode)) { continue }

    # Monitor name: \\?\DISPLAY#<model>#<instance>#{guid} matches WmiMonitorID's DISPLAY\<model>\<instance>.
    $name = ''
    $mon = [Displays]::NewDevice()
    if ([Displays]::EnumDisplayDevices($adapter.DeviceName, 0, [ref]$mon, $INTERFACE_NAME)) {
        $parts = $mon.DeviceID -split '#'
        if ($parts.Count -ge 3) { $name = $edidNames["DISPLAY\$($parts[1])\$($parts[2])".ToUpper()] }
        if (-not $name) { $name = $mon.DeviceString }
    }
    if (-not $name) { $name = $adapter.DeviceName }

    $dpi = [Displays]::Dpi($mode.dmPositionX + 1, $mode.dmPositionY + 1)
    $rows += [pscustomobject]@{
        Name    = $name
        Res     = '{0} x {1}' -f $mode.dmPelsWidth, $mode.dmPelsHeight
        Hz      = '{0} Hz' -f $mode.dmDisplayFrequency
        Scale   = if ($dpi) { '{0}%' -f [math]::Round($dpi * 100 / 96) } else { '?' }
        Primary = [bool]($adapter.StateFlags -band $PRIMARY)
        Adapter = $adapter.DeviceString
    }
}

Write-Host ''
Write-Host ('  {0,-34} {1,-13} {2,-8} {3,-8} {4}' -f 'Monitor', 'Resolution', 'Refresh', 'Scaling', 'Graphics') -ForegroundColor Yellow
Write-Host '  ------------------------------------------------------------------------------------' -ForegroundColor DarkGray
foreach ($r in $rows) {
    $label = if ($r.Primary) { "$($r.Name) (main)" } else { $r.Name }
    Write-Host ('  {0,-34} {1,-13} {2,-8} {3,-8} {4}' -f $label, $r.Res, $r.Hz, $r.Scale, $r.Adapter)
}
Write-Host ''
Write-Host "  $($rows.Count) monitor(s) connected."
exit 0
