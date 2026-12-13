# Win11-Linux-Rice 1-Click Installer
# Installs GlazeWM + YASB + Flow Launcher + Terminal/Fastfetch/OhMyPosh/btop + Catppuccin Mocha configs + 1-click Switcher
param(
    [switch]$IncludeOptionalApps,
    [switch]$EnableStartup = $true
)

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "   Win11-Linux-Rice (Catppuccin Mocha) 1-Click Setup " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

# Determine source root (if run from extracted repo, use $PSScriptRoot; otherwise download from GitHub)
$sourceRoot = $PSScriptRoot
$tempClone = $null
if (-not (Test-Path (Join-Path $sourceRoot 'GlazeWM\config.yaml'))) {
    Write-Host "[1/7] Downloading latest configuration pack from GitHub..." -ForegroundColor Yellow
    $zipPath = Join-Path $env:TEMP 'Win11-Linux-Rice-main.zip'
    $extractDir = Join-Path $env:TEMP 'Win11-Linux-Rice-extract'
    if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force }
    Invoke-WebRequest -Uri 'https://github.com/kraigurinrin/Win11-Linux-Rice/archive/refs/heads/main.zip' -OutFile $zipPath
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    $sourceRoot = Join-Path $extractDir 'Win11-Linux-Rice-main'
    $tempClone = $extractDir
}

# 1. Backup existing configs
$backupDir = Join-Path $env:USERPROFILE ("Win11-Linux-Rice-Backup-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
function Backup-IfExists($src, $rel) {
    if (Test-Path $src) {
        $dst = Join-Path $backupDir $rel
        $parent = Split-Path $dst -Parent
        if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
        Copy-Item $src $dst -Recurse -Force
    }
}

Write-Host "[2/7] Installing core apps via winget..." -ForegroundColor Yellow
$corePkgs = @(
    'glzr-io.glazewm',
    'AmN.yasb',
    'Flow-Launcher.Flow-Launcher',
    'RamenSoftware.Windhawk',
    'JanDeDobbeleer.OhMyPosh',
    'Fastfetch-cli.Fastfetch',
    'aristocratos.btop4win',
    'karlstav.cava'
)
if ($IncludeOptionalApps) {
    $corePkgs += @('Obsidian.Obsidian', 'OBSProject.OBSStudio', 'ImputNet.Helium')
}
foreach ($pkg in $corePkgs) {
    Write-Host "  -> Installing $pkg"
    if ($pkg -eq 'glzr-io.glazewm') {
        winget install --id $pkg --version 3.9.1 -e --source winget --accept-package-agreements --accept-source-agreements --silent --force | Out-Null
    } else {
        winget install --id $pkg -e --source winget --accept-package-agreements --accept-source-agreements --silent | Out-Null
    }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  WARN: $pkg install exited with code $LASTEXITCODE" -ForegroundColor DarkYellow
    }
}

# Refresh PATH
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

Write-Host "[3/7] Installing JetBrainsMono Nerd Font & Monocraft..." -ForegroundColor Yellow
$fontsFolder = "$env:SystemRoot\Fonts"
$fontReg = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
try {
    $jbZip = Join-Path $env:TEMP 'JetBrainsMono.zip'
    $jbDir = Join-Path $env:TEMP 'JetBrainsMonoNF'
    Invoke-WebRequest -Uri 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip' -OutFile $jbZip
    if (Test-Path $jbDir) { Remove-Item $jbDir -Recurse -Force }
    Expand-Archive -Path $jbZip -DestinationPath $jbDir -Force
    Get-ChildItem $jbDir -Filter '*.ttf' | ForEach-Object {
        $d = Join-Path $fontsFolder $_.Name
        if (-not (Test-Path $d)) { Copy-Item $_.FullName $d -Force }
        $name = [IO.Path]::GetFileNameWithoutExtension($_.Name) + ' (TrueType)'
        New-ItemProperty -Path $fontReg -Name $name -Value $_.Name -PropertyType String -Force | Out-Null
    }
} catch { Write-Host "  WARN: JetBrainsMono font install skipped: $($_.Exception.Message)" -ForegroundColor DarkYellow }

try {
    $monoDest = Join-Path $fontsFolder 'Monocraft-nerd-fonts-patched.ttc'
    if (-not (Test-Path $monoDest)) {
        Invoke-WebRequest -Uri 'https://github.com/IdreesInc/Monocraft/releases/download/v4.2.1/Monocraft-nerd-fonts-patched.ttc' -OutFile $monoDest
        New-ItemProperty -Path $fontReg -Name 'Monocraft Nerd Font (TrueType)' -Value 'Monocraft-nerd-fonts-patched.ttc' -PropertyType String -Force | Out-Null
    }
} catch { Write-Host "  WARN: Monocraft font install skipped: $($_.Exception.Message)" -ForegroundColor DarkYellow }

Write-Host "[4/7] Downloading Catppuccin Oh My Posh theme & CozyPixels wallpapers..." -ForegroundColor Yellow
$ompDir = "$env:USERPROFILE\.config\oh-my-posh"
New-Item -ItemType Directory -Path $ompDir -Force | Out-Null
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/catppuccin_mocha.omp.json' -OutFile "$ompDir\catppuccin_mocha.omp.json"

$wallDir = "$env:USERPROFILE\Pictures\Wallpapers\CozyPixels"
if (-not (Test-Path $wallDir) -and (Get-Command git -ErrorAction SilentlyContinue)) {
    New-Item -ItemType Directory -Path (Split-Path $wallDir -Parent) -Force | Out-Null
    git clone --depth 1 https://github.com/SleepyCatHey/CozyPixels.git $wallDir
} else {
    New-Item -ItemType Directory -Path $wallDir -Force | Out-Null
}

Write-Host "[5/7] Backing up & applying customized configs..." -ForegroundColor Yellow
# GlazeWM
$glazeDir = "$env:USERPROFILE\.glzr\glazewm"
Backup-IfExists "$glazeDir\config.yaml" 'GlazeWM\config.yaml'
New-Item -ItemType Directory -Path $glazeDir -Force | Out-Null
Copy-Item "$sourceRoot\GlazeWM\config.yaml" "$glazeDir\config.yaml" -Force

# YASB
$yasbDir = "$env:USERPROFILE\.config\yasb"
Backup-IfExists "$yasbDir\config.yaml" 'YASB\config.yaml'
Backup-IfExists "$yasbDir\styles.css" 'YASB\styles.css'
New-Item -ItemType Directory -Path $yasbDir -Force | Out-Null
$yasbRaw = [IO.File]::ReadAllText("$sourceRoot\YASB\config.yaml", [Text.Encoding]::UTF8)
$yasbRaw = $yasbRaw.Replace('{{WALLPAPER_DIR}}', $wallDir.Replace('\', '\\'))
[IO.File]::WriteAllText("$yasbDir\config.yaml", $yasbRaw, $utf8NoBom)
Copy-Item "$sourceRoot\YASB\styles.css" "$yasbDir\styles.css" -Force

# Fastfetch
$ffDir = "$env:USERPROFILE\.config\fastfetch"
Backup-IfExists "$ffDir\config.jsonc" 'Fastfetch\config.jsonc'
New-Item -ItemType Directory -Path $ffDir -Force | Out-Null
$ffRaw = [IO.File]::ReadAllText("$sourceRoot\Fastfetch\config.jsonc", [Text.Encoding]::UTF8)
$ffRaw = $ffRaw.Replace('{{USERPROFILE_FWD}}', $env:USERPROFILE.Replace('\', '/'))
[IO.File]::WriteAllText("$ffDir\config.jsonc", $ffRaw, $utf8NoBom)
Copy-Item "$sourceRoot\Fastfetch\ascii.txt" "$ffDir\ascii.txt" -Force

# PowerShell profile + execution policy
$psDir = "$env:USERPROFILE\Documents\WindowsPowerShell"
Backup-IfExists "$psDir\Microsoft.PowerShell_profile.ps1" 'PowerShell\Microsoft.PowerShell_profile.ps1'
New-Item -ItemType Directory -Path $psDir -Force | Out-Null
Copy-Item "$sourceRoot\PowerShell\Microsoft.PowerShell_profile.ps1" "$psDir\Microsoft.PowerShell_profile.ps1" -Force
Unblock-File -Path "$psDir\Microsoft.PowerShell_profile.ps1" -ErrorAction SilentlyContinue
$ep = Get-ExecutionPolicy -Scope CurrentUser
if ($ep -eq 'Undefined' -or $ep -eq 'Restricted') { Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force }

# Windows Terminal
$wtDir = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
if (Test-Path $wtDir) {
    Backup-IfExists "$wtDir\settings.json" 'Terminal\settings.json'
    Copy-Item "$sourceRoot\Terminal\settings.json" "$wtDir\settings.json" -Force
}

# Flow Launcher theme + Settings
$flThemeDir = "$env:APPDATA\FlowLauncher\Themes"
New-Item -ItemType Directory -Path $flThemeDir -Force | Out-Null
Copy-Item "$sourceRoot\FlowLauncher\Catppuccin Mocha.xaml" "$flThemeDir\Catppuccin Mocha.xaml" -Force
$flSettingsDir = "$env:APPDATA\FlowLauncher\Settings"
$flSettings = "$flSettingsDir\Settings.json"
Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
if (Test-Path $flSettings) {
    $flJson = Get-Content $flSettings -Raw | ConvertFrom-Json
    $flJson.Theme = 'Catppuccin Mocha'
    [IO.File]::WriteAllText($flSettings, ($flJson | ConvertTo-Json -Depth 10), $utf8NoBom)
} else {
    New-Item -ItemType Directory -Path $flSettingsDir -Force | Out-Null
    [IO.File]::WriteAllText($flSettings, (@{ Theme = 'Catppuccin Mocha' } | ConvertTo-Json), $utf8NoBom)
}

# Cava & OBS
$cavaDir = "$env:USERPROFILE\.config\cava"
New-Item -ItemType Directory -Path $cavaDir -Force | Out-Null
Copy-Item "$sourceRoot\Cava\config" "$cavaDir\config" -Force
$obsThemes = "$env:APPDATA\obs-studio\themes"
New-Item -ItemType Directory -Path $obsThemes -Force | Out-Null
Copy-Item "$sourceRoot\OBS\Catppuccin_Mocha.ovt" "$obsThemes\Catppuccin_Mocha.ovt" -Force

# VSCode (if installed)
if (Get-Command code -ErrorAction SilentlyContinue) {
    $vscSettings = "$env:APPDATA\Code\User\settings.json"
    Backup-IfExists $vscSettings 'VSCode\settings.json'
    New-Item -ItemType Directory -Path (Split-Path $vscSettings -Parent) -Force | Out-Null
    Copy-Item "$sourceRoot\VSCode\settings.json" $vscSettings -Force
    code --install-extension Catppuccin.catppuccin-vsc --force | Out-Null
    code --install-extension Catppuccin.catppuccin-vsc-icons --force | Out-Null
    code --install-extension tonybaloney.vscode-pets --force | Out-Null
}

Write-Host "[6/7] Installing 1-Click Switcher & TaskbarGuard..." -ForegroundColor Yellow
$switcherDir = "$env:USERPROFILE\.config\win11-linux-rice"
New-Item -ItemType Directory -Path $switcherDir -Force | Out-Null
Copy-Item "$sourceRoot\Switcher\Switch-DesktopMode.ps1" "$switcherDir\Switch-DesktopMode.ps1" -Force
Unblock-File -Path "$switcherDir\Switch-DesktopMode.ps1" -ErrorAction SilentlyContinue
Copy-Item "$sourceRoot\Switcher\TaskbarGuard.cs" "$switcherDir\TaskbarGuard.cs" -Force
if (Test-Path "$sourceRoot\Switcher\TaskbarHelper.cs") {
    Copy-Item "$sourceRoot\Switcher\TaskbarHelper.cs" "$switcherDir\TaskbarHelper.cs" -Force
}

$csc = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (Test-Path $csc) {
    & $csc /nologo /target:winexe /optimize+ /out:"$switcherDir\TaskbarGuard.exe" "$switcherDir\TaskbarGuard.cs"
    if (Test-Path "$switcherDir\TaskbarHelper.cs") {
        & $csc /nologo /target:library /optimize+ /out:"$switcherDir\TaskbarHelper.dll" "$switcherDir\TaskbarHelper.cs"
    }
}

$wsh = New-Object -ComObject WScript.Shell
$desktop = [Environment]::GetFolderPath('Desktop')
$startMenu = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
foreach ($dir in @($desktop, $startMenu)) {
    $sc = $wsh.CreateShortcut((Join-Path $dir 'Switch Linux-Windows.lnk'))
    $sc.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
    $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$switcherDir\Switch-DesktopMode.ps1`" -Mode Toggle"
    $sc.WorkingDirectory = $switcherDir
    $sc.IconLocation = "$env:SystemRoot\System32\shell32.dll,238"
    $sc.Description = "1-Click toggle between Linux Rice and Windows"
    $sc.Save()
}

if ($EnableStartup) {
    $startupLnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\Launch-Linux-Mode.lnk"
    if (Test-Path $startupLnk) { Remove-Item $startupLnk -Force -ErrorAction SilentlyContinue }
    try {
        $act = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$switcherDir\Switch-DesktopMode.ps1`" -Mode Linux -Quiet" -WorkingDirectory $switcherDir
        $trg = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 1) -Priority 4 -MultipleInstances IgnoreNew
        Register-ScheduledTask -TaskName 'Win11LinuxRiceBoot' -Action $act -Trigger $trg -Settings $set -Description "Instant logon launch for GlazeWM + YASB + Flow Launcher + TaskbarGuard" -Force | Out-Null
    } catch {
        $sc2 = $wsh.CreateShortcut($startupLnk)
        $sc2.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        $sc2.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$switcherDir\Switch-DesktopMode.ps1`" -Mode Linux -Quiet"
        $sc2.WorkingDirectory = $switcherDir
        $sc2.IconLocation = "$env:SystemRoot\System32\shell32.dll,238"
        $sc2.Save()
    }
}

Write-Host "[7/7] Launching Linux Desktop Mode..." -ForegroundColor Yellow
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "$switcherDir\Switch-DesktopMode.ps1" -Mode Linux

if ($tempClone -and (Test-Path $tempClone)) { Remove-Item $tempClone -Recurse -Force -ErrorAction SilentlyContinue }

Write-Host ""
Write-Host "Setup complete! Backup saved at: $backupDir" -ForegroundColor Green
Write-Host "Use 'Switch Linux-Windows' on your Desktop to toggle anytime." -ForegroundColor Green
