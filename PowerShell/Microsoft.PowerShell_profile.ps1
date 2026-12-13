# UTF-8 + Oh My Posh + Fastfetch (Catppuccin Mocha setup)
try {
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    chcp 65001 > $null
} catch {}

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$env:USERPROFILE\.config\oh-my-posh\catppuccin_mocha.omp.json" | Invoke-Expression
}

if (-not [Console]::IsOutputRedirected) {
    Clear-Host
    if (Get-Command fastfetch -ErrorAction SilentlyContinue) {
        fastfetch -c "$env:USERPROFILE/.config/fastfetch/config.jsonc"
    }
}
