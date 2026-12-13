// SetupBootstrap.cs - 1-Click Setup Launcher for Win11-Linux-Rice
using System;
using System.Diagnostics;
using System.IO;
using System.Net;

static class SetupBootstrap
{
    [STAThread]
    static int Main(string[] args)
    {
        Console.Title = "Win11-Linux-Rice 1-Click Setup";
        Console.WriteLine("Preparing Win11-Linux-Rice 1-Click Setup...");

        string baseDir = AppDomain.CurrentDomain.BaseDirectory;
        string localScript = Path.Combine(baseDir, "Setup.ps1");
        string scriptToRun = localScript;

        if (!File.Exists(localScript))
        {
            string tempScript = Path.Combine(Path.GetTempPath(), "Win11-Linux-Rice-Setup.ps1");
            try
            {
                ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072; // TLS 1.2
                using (var wc = new WebClient())
                {
                    wc.Headers.Add("User-Agent", "Win11-Linux-Rice-Setup");
                    wc.DownloadFile("https://raw.githubusercontent.com/kraigurinrin/Win11-Linux-Rice/main/Setup.ps1", tempScript);
                }
                scriptToRun = tempScript;
            }
            catch (Exception ex)
            {
                Console.WriteLine("Failed to download Setup.ps1: " + ex.Message);
                Console.WriteLine("Press any key to exit...");
                Console.ReadKey();
                return 1;
            }
        }

        var psi = new ProcessStartInfo
        {
            FileName = "powershell.exe",
            Arguments = "-NoProfile -ExecutionPolicy Bypass -File \"" + scriptToRun + "\"",
            UseShellExecute = true,
            Verb = "runas"
        };

        try
        {
            var proc = Process.Start(psi);
            if (proc != null)
            {
                proc.WaitForExit();
                return proc.ExitCode;
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine("Setup cancelled or failed: " + ex.Message);
            Console.WriteLine("Press any key to exit...");
            Console.ReadKey();
            return 1;
        }
        return 0;
    }
}
