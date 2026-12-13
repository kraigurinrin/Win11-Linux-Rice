# Win11-Linux-Rice (Catppuccin Mocha)

A complete, 1-click Windows 11 Linux-style tiling desktop setup based on [SleepyCatHey/Ultimate-Win11-Setup](https://github.com/SleepyCatHey/Ultimate-Win11-Setup), pre-configured with quality-of-life fixes and an instant **Linux ↔ Windows Mode Switcher**.

## 1-Click Install (Recommended)

1. Go to [**Releases**](https://github.com/kraigurinrin/Win11-Linux-Rice/releases/latest)
2. Download **`Win11-Linux-Rice-Setup.exe`**
3. Double-click it and accept the UAC prompt — it automatically:
   - Backs up your existing configs to `%USERPROFILE%\Win11-Linux-Rice-Backup-*`
   - Installs **GlazeWM**, **YASB**, **Flow Launcher**, **Windhawk**, **Oh My Posh**, **Fastfetch**, **btop4win**, **Cava**
   - Installs **JetBrainsMono Nerd Font** & **Monocraft Nerd Font**
   - Clones **CozyPixels** wallpapers (`Alt + W` in YASB)
   - Applies Catppuccin Mocha configs for Terminal (`launchMode: focus`), PowerShell, Fastfetch (`position: top`), VSCode, Flow Launcher, Cava, and OBS
   - Installs **Switch Linux-Windows.lnk** on your Desktop + **TaskbarGuard** (locks Windows taskbar hidden in Linux mode, restores cleanly in Windows mode)

## Keybindings (Linux Mode)

| Shortcut | Action |
|---|---|
| `Alt + Space` | Open **Flow Launcher** |
| `Alt + V` | Open **Windows Terminal** |
| `Alt + W` | Open **YASB Wallpaper Gallery** |
| `Alt + 1..9` | Switch to workspace `1..9` |
| `Alt + Shift + 1..9` | Move window to workspace `1..9` |
| `Alt + H/J/K/L` (or Arrows) | Focus left / down / up / right |
| `Alt + Shift + H/J/K/L` | Move window left / down / up / right |
| `Alt + D` | Toggle tiling direction (horizontal / vertical) |
| `Alt + F` | Toggle fullscreen |
| `Alt + Shift + Space` | Toggle floating window |
| `Alt + R` | Enter resize mode (`Esc` / `Enter` / `Alt + R` to exit) |
| `Alt + Shift + Q` | Close focused window |
| `Alt + Shift + P` | Pause / resume GlazeWM |

## Switching Back to Windows

Double-click **`Switch Linux-Windows`** on your Desktop (or search it in Flow Launcher / Start Menu) to cleanly exit GlazeWM/YASB/Flow Launcher and restore the native Windows taskbar in 1 click.
