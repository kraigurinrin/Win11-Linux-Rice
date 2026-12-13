# C:\Users\LOQ\.gemini\antigravity\scratch\Ultimate-Win11-Setup\Switch-DesktopMode.ps1
# PowerShell / Switch-DesktopMode.ps1 / Windows PowerShell 5.1 / GlazeWM + YASB + Flow Launcher + Taskbar
param(
    [ValidateSet('Toggle', 'Linux', 'Windows')]
    [string]$Mode = 'Toggle',
    [switch]$Quiet
)

$ErrorActionPreference = 'SilentlyContinue'

$helperDll = Join-Path $PSScriptRoot 'TaskbarHelper.dll'
if (Test-Path $helperDll) {
    Add-Type -Path $helperDll
} else {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class TaskbarHelper {
    private const uint ABM_SETSTATE = 0x0000000a;
    private const int ABS_AUTOHIDE = 0x0000001;
    private const int ABS_ALWAYSONTOP = 0x0000002;

    [StructLayout(LayoutKind.Sequential)]
    private struct RECT {
        public int left, top, right, bottom;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct APPBARDATA {
        public int cbSize;
        public IntPtr hWnd;
        public uint uCallbackMessage;
        public uint uEdge;
        public RECT rc;
        public int lParam;
    }

    [DllImport("shell32.dll")]
    private static extern IntPtr SHAppBarMessage(uint dwMessage, ref APPBARDATA pData);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern IntPtr FindWindowEx(IntPtr hwndParent, IntPtr hwndChildAfter, string lpszClass, string lpszWindow);

    [DllImport("user32.dll")]
    private static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    private const int SW_HIDE = 0;
    private const int SW_SHOW = 5;

    public static void SetAutoHide(bool autoHide) {
        IntPtr hwnd = FindWindow("Shell_TrayWnd", null);
        if (hwnd == IntPtr.Zero) return;
        APPBARDATA abd = new APPBARDATA();
        abd.cbSize = Marshal.SizeOf(typeof(APPBARDATA));
        abd.hWnd = hwnd;
        abd.lParam = autoHide ? ABS_AUTOHIDE : ABS_ALWAYSONTOP;
        SHAppBarMessage(ABM_SETSTATE, ref abd);
    }

    public static void SetVisible(bool visible) {
        int cmd = visible ? SW_SHOW : SW_HIDE;
        IntPtr primary = FindWindow("Shell_TrayWnd", null);
        if (primary != IntPtr.Zero) ShowWindow(primary, cmd);

        IntPtr sec = IntPtr.Zero;
        while ((sec = FindWindowEx(IntPtr.Zero, sec, "Shell_SecondaryTrayWnd", null)) != IntPtr.Zero) {
            ShowWindow(sec, cmd);
        }
    }
}
"@
}

function Show-Notification {
    param([string]$Title, [string]$Body)
    if ($Quiet) { return }
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $notify = New-Object System.Windows.Forms.NotifyIcon
        $notify.Icon = [System.Drawing.SystemIcons]::Information
        $notify.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
        $notify.BalloonTipTitle = $Title
        $notify.BalloonTipText = $Body
        $notify.Visible = $true
        $notify.ShowBalloonTip(2500)
        Start-Sleep -Milliseconds 2700
        $notify.Dispose()
    } catch {}
}

$glazeCli = 'C:\Program Files\glzr.io\GlazeWM\cli\glazewm.exe'
$glazeExe = 'C:\Program Files\glzr.io\GlazeWM\glazewm.exe'
if (-not (Test-Path $glazeExe)) { $glazeExe = $glazeCli }

$yasbExe  = 'C:\Program Files\YASB\yasb.exe'
$yasbCli  = 'C:\Program Files\YASB\yasbc.exe'
$flowExe  = Join-Path $env:LOCALAPPDATA 'FlowLauncher\Flow.Launcher.exe'
$guardExe = Join-Path $PSScriptRoot 'TaskbarGuard.exe'

$isLinuxActive = [bool]((Get-Process -Name 'glazewm' -ErrorAction SilentlyContinue) -or (Get-Process -Name 'yasb' -ErrorAction SilentlyContinue))

if ($Mode -eq 'Toggle') {
    $target = if ($isLinuxActive) { 'Windows' } else { 'Linux' }
} else {
    $target = $Mode
}

if ($target -eq 'Linux') {
    for ($i = 0; $i -lt 50 -and -not (Get-Process -Name 'explorer' -ErrorAction SilentlyContinue); $i++) {
        Start-Sleep -Milliseconds 100
    }
    [TaskbarHelper]::SetAutoHide($true)
    [TaskbarHelper]::SetVisible($false)

    $startedGlaze = $false
    if ((Test-Path $glazeExe) -and -not (Get-Process -Name 'glazewm' -ErrorAction SilentlyContinue)) {
        if ($glazeExe -eq $glazeCli) {
            Start-Process -FilePath $glazeExe -ArgumentList 'start' -WindowStyle Hidden
        } else {
            Start-Process -FilePath $glazeExe -WindowStyle Hidden
        }
        $startedGlaze = $true
    }
    if ((Test-Path $yasbExe) -and -not (Get-Process -Name 'yasb' -ErrorAction SilentlyContinue)) {
        Start-Process -FilePath $yasbExe
    }
    if ((Test-Path $flowExe) -and -not (Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue)) {
        Start-Process -FilePath $flowExe
    }
    if ((Test-Path $guardExe) -and -not (Get-Process -Name 'TaskbarGuard' -ErrorAction SilentlyContinue)) {
        Start-Process -FilePath $guardExe
    }
    if ($startedGlaze) {
        Start-Sleep -Milliseconds 1500
        if (-not (Get-Process -Name 'glazewm' -ErrorAction SilentlyContinue)) {
            if ($glazeExe -eq $glazeCli) {
                Start-Process -FilePath $glazeExe -ArgumentList 'start' -WindowStyle Hidden
            } else {
                Start-Process -FilePath $glazeExe -WindowStyle Hidden
            }
        }
        [TaskbarHelper]::SetVisible($false)
    }

    Show-Notification -Title 'Desktop Mode: Linux' -Body 'GlazeWM + YASB + Flow Launcher active. Taskbar locked hidden.'
} else {
    # Stop TaskbarGuard first so it doesn't re-hide the taskbar
    Get-Process -Name 'TaskbarGuard' -ErrorAction SilentlyContinue | Stop-Process -Force

    # Clean exit GlazeWM first so cloaked windows on all workspaces are restored
    if (Test-Path $glazeCli) {
        & $glazeCli command wm-exit 2>$null
        Start-Sleep -Milliseconds 600
    }
    Get-Process -Name 'glazewm' -ErrorAction SilentlyContinue | Stop-Process -Force

    if (Test-Path $yasbCli) {
        & $yasbCli stop 2>$null
        Start-Sleep -Milliseconds 400
    }
    Get-Process -Name 'yasb' -ErrorAction SilentlyContinue | Stop-Process -Force

    Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue | Stop-Process -Force

    [TaskbarHelper]::SetVisible($true)
    [TaskbarHelper]::SetAutoHide($false)

    Show-Notification -Title 'Desktop Mode: Windows' -Body 'GlazeWM, YASB, and Flow Launcher stopped. Native Windows taskbar restored.'
}
