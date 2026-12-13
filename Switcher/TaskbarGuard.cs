// C:\Users\LOQ\.gemini\antigravity\scratch\Ultimate-Win11-Setup\TaskbarGuard.cs
// C# / TaskbarGuard.cs / .NET Framework 4.x WinExe / Keep Windows taskbar hidden while Linux mode (GlazeWM/YASB) is active
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;

static class TaskbarGuard
{
    private const int SW_HIDE = 0;
    private const int SW_SHOW = 5;

    [DllImport("user32.dll", SetLastError = true)]
    private static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern IntPtr FindWindowEx(IntPtr hwndParent, IntPtr hwndChildAfter, string lpszClass, string lpszWindow);

    [DllImport("user32.dll")]
    private static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    private static extern bool IsWindowVisible(IntPtr hWnd);

    private static void SetTaskbarVisible(bool visible)
    {
        int cmd = visible ? SW_SHOW : SW_HIDE;
        IntPtr primary = FindWindow("Shell_TrayWnd", null);
        if (primary != IntPtr.Zero && IsWindowVisible(primary) != visible)
        {
            ShowWindow(primary, cmd);
        }

        IntPtr sec = IntPtr.Zero;
        while ((sec = FindWindowEx(IntPtr.Zero, sec, "Shell_SecondaryTrayWnd", null)) != IntPtr.Zero)
        {
            if (IsWindowVisible(sec) != visible)
            {
                ShowWindow(sec, cmd);
            }
        }
    }

    private static bool IsRunning(string procName)
    {
        Process[] procs = Process.GetProcessesByName(procName);
        bool running = procs.Length > 0;
        for (int i = 0; i < procs.Length; i++)
        {
            try { procs[i].Dispose(); } catch { }
        }
        return running;
    }

    private static bool IsLinuxModeRunning()
    {
        return IsRunning("glazewm") || IsRunning("yasb");
    }

    [STAThread]
    static void Main()
    {
        bool createdNew;
        using (var mutex = new Mutex(true, "Local\\UltimateWin11_TaskbarGuard", out createdNew))
        {
            if (!createdNew) return;

            // Brief grace period on startup while GlazeWM/YASB spin up
            int idleChecks = 0;
            while (true)
            {
                if (IsLinuxModeRunning())
                {
                    idleChecks = 0;
                    SetTaskbarVisible(false);
                }
                else
                {
                    idleChecks++;
                    if (idleChecks >= 9) // ~3.15s after both GlazeWM & YASB stopped -> auto-restore taskbar
                    {
                        SetTaskbarVisible(true);
                        return;
                    }
                }
                Thread.Sleep(350);
            }
        }
    }
}
