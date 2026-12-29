#!/usr/bin/env bash

set -e

echo "=== Installing Neovim configuration (Linux) ==="

# Paths
CONFIG_DIR="$HOME/.config/nvim"
REPO_DIR="$(dirname "$(realpath "$0")")/nvim"

# 1. Remove old config
if [ -d "$CONFIG_DIR" ]; then
    echo "Removing old configuration..."
    rm -rf "$CONFIG_DIR"
fi

# 2. Create symlink
echo "Creating symlink..."
ln -s "$REPO_DIR" "$CONFIG_DIR"
echo "Symlink created: $CONFIG_DIR -> $REPO_DIR"

# 3. Detect distro
if [ -f /etc/debian_version ]; then
    DISTRO="debian"
elif [ -f /etc/fedora-release ]; then
    DISTRO="fedora"
elif [ -f /etc/arch-release ]; then
    DISTRO="arch"
else
    echo "Unsupported Linux distribution."
    exit 1
fi

echo "Detected distro: $DISTRO"

# 4. Install Rust toolchain (rustup preferred over the distro cargo package:
#    distro rustc is often too old to compile the current tree-sitter-cli).
#    Running this before the distro packages also makes the stylua fallback
#    below reliable on distros without Rust.
if ! command -v cargo >/dev/null 2>&1; then
    echo "Installing Rust toolchain via rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    . "$HOME/.cargo/env"
fi

# 5. Install dependencies
case $DISTRO in
    debian)
        sudo apt update
        sudo apt install -y git ripgrep fd-find fzf neovim python3 python3-pip clangd clang-format
        pip3 install ruff
        sudo apt install -y stylua || cargo install stylua
        # Fix fd name
        if [ ! -f /usr/local/bin/fd ]; then
            sudo ln -s /usr/bin/fdfind /usr/local/bin/fd
        fi
        ;;
    fedora)
        sudo dnf install -y git ripgrep fd-find fzf neovim python3 python3-pip clang-tools-extra
        pip3 install ruff
        sudo dnf install -y stylua || cargo install stylua
        ;;
    arch)
        sudo pacman -S --needed --noconfirm git ripgrep fd fzf neovim python python-pip ruff clang stylua
        ;;
esac

# 6. Install tree-sitter CLI via cargo (latest; distro packages lag behind —
#    nvim-treesitter requires >= 0.26.1). First compile takes several minutes.
if ! "$HOME/.cargo/bin/tree-sitter" --version >/dev/null 2>&1; then
    echo "Installing tree-sitter-cli via cargo..."
    cargo install tree-sitter-cli --locked
fi

# 7. A distro tree-sitter package may shadow the cargo build depending on
#    PATH order. Offer to remove it — default is keep (it's harmless when
#    ~/.cargo/bin comes first on PATH; check with `which -a tree-sitter`).
DISTRO_TS_PRESENT=0
case $DISTRO in
    debian)
        if dpkg -s tree-sitter-cli >/dev/null 2>&1; then DISTRO_TS_PRESENT=1; fi
        ;;
    fedora)
        if rpm -q tree-sitter >/dev/null 2>&1; then DISTRO_TS_PRESENT=1; fi
        ;;
    arch)
        if pacman -Q tree-sitter-cli >/dev/null 2>&1; then DISTRO_TS_PRESENT=1; fi
        ;;
esac

if [ "$DISTRO_TS_PRESENT" = 1 ]; then
    echo ""
    echo "A distro tree-sitter package is installed. Depending on PATH order,"
    echo "it may shadow the cargo-built CLI (~/.cargo/bin/tree-sitter)."
    if [ -t 0 ]; then
        read -r -p "Remove the distro package? [y/N] " REMOVE_TS || REMOVE_TS=""
        case "$REMOVE_TS" in
            [yY]*)
                case $DISTRO in
                    debian) sudo apt remove -y tree-sitter-cli ;;
                    fedora) sudo dnf remove -y tree-sitter ;;
                    arch)   sudo pacman -R --noconfirm tree-sitter-cli ;;
                esac
                ;;
            *)
                echo "Keeping it — just make sure ~/.cargo/bin comes before it"
                echo "on PATH (check: which -a tree-sitter)."
                ;;
        esac
    else
        echo "Non-interactive run — keeping it. Remove manually if it shadows the cargo CLI."
    fi
fi

# 8. Install Nerd Fonts (JetBrainsMono)
echo "Installing Nerd Fonts (JetBrainsMono)..."
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
wget -q https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -o JetBrainsMono.zip
rm JetBrainsMono.zip
fc-cache -fv

# 9. Remove legacy FASTBuild query symlinks — nvim-treesitter now installs the
#    queries itself from the grammar repo (a stale after/ symlink would shadow
#    them).
LEGACY_QUERIES="$REPO_DIR/after/queries/fastbuild"
if [ -L "$LEGACY_QUERIES" ]; then
    echo "Removing legacy FASTBuild query symlink..."
    rm "$LEGACY_QUERIES"
fi

echo "=== Installation complete. Launch Neovim. ==="
echo "NOTE: make sure ~/.cargo/bin is on your PATH so Neovim finds the cargo-built tree-sitter CLI."
