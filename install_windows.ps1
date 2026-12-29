# ============================
#  Neovim Windows Installer
# ============================

Write-Host "=== Installing Neovim configuration ==="

# Paths
$localAppData = $env:LOCALAPPDATA
$nvimConfigPath = Join-Path $localAppData "nvim"
$repoConfigPath = Join-Path $PSScriptRoot "nvim"

# 1. Remove old config
if (Test-Path $nvimConfigPath) {
    Write-Host "Removing old configuration..."
    Remove-Item $nvimConfigPath -Recurse -Force
}

# 2. Create symlink
Write-Host "Creating symlink..."
New-Item -ItemType SymbolicLink -Path $nvimConfigPath -Target $repoConfigPath | Out-Null

Write-Host "Symlink created:"
Write-Host "$nvimConfigPath -> $repoConfigPath"

# 3. Install dependencies via Scoop
if (Get-Command scoop -ErrorAction SilentlyContinue) {
    Write-Host "Installing dependencies via Scoop..."

    scoop install git ripgrep fd fzf neovim

    # Nerd Fonts (JetBrainsMono)
    scoop bucket add nerd-fonts
    scoop install JetBrainsMono-NF
    # tree-sitter CLI (required by nvim-treesitter to compile parser)
    scoop install tree-sitter

    # LSP + formatters
    scoop install lua-language-server
    scoop install llvm            # contains clangd + clang-format
    scoop install stylua
    scoop install python          # for Ruff
    pip install ruff
} else {
    Write-Host "Scoop is not installed - skipping dependency installation."
    Write-Host "Install Scoop with:"
    Write-Host 'Set-ExecutionPolicy RemoteSigned -Scope CurrentUser'
    Write-Host 'iwr -useb get.scoop.sh | iex'
}

# FASTBuild (.bff) queries are now installed by nvim-treesitter from the grammar repo.
# Remove the legacy junction if present - it would shadow the installed queries.
$legacyQueries = Join-Path $repoConfigPath "after\queries\fastbuild"
$legacyItem = Get-Item $legacyQueries -Force -ErrorAction SilentlyContinue
if ($legacyItem -and ($legacyItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
    Write-Host "Removing legacy FASTBuild query junction..."
    $legacyItem.Delete()
}

Write-Host "Installation complete - launch Neovim."
