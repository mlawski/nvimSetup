# 🅽 nvimSetup

Personal Neovim configuration designed to work on both **Windows** and **Linux**.  
This repository contains:

- full Neovim config (`nvim/`)
- automatic installer for Linux (`install_linux.sh`)
- automatic installer for Windows (`install_windows.ps1`)
- symlink creation (so Neovim always loads this repo as its config)
- installation of required CLI tools (see the per-OS installer sections below)
- plugin management via **lazy.nvim**
- ready-to-use IDE setup for **C++**, **Lua**, **Python**, **Rust**, and **FASTBuild** (`.bff`)
- **DAP** debugging support for **C/C++**, **Rust** (`codelldb`) and **Python** (`debugpy`) via `nvim-dap` / `nvim-dap-ui`
- **Mason** for easy management of LSP servers, DAP adapters, linters, and formatters

---

## 📁 Repository structure

- `nvim/`: The main Neovim configuration directory.
  - `init.lua`: Entry point for the Neovim configuration.
  - `lua/`: Contains modular Lua configurations.
    - `options.lua`: Centralizes all Neovim settings.
    - `keymaps.lua`: Custom keybindings.
    - `plugins.lua`: Configuration for plugin management.
    - `lsp.lua`: LSP (Language Server Protocol) setup.
- `install_linux.sh`: Shell script for automated installation on Linux systems.
- `install_windows.ps1`: PowerShell script for automated installation on Windows systems.

---

# 🚀 Features

- **lazy.nvim** plugin manager (auto‑bootstrap)
- **LSP server configs defined in Lua** (Neovim 0.11+ `vim.lsp.config` API) — no lspconfig plugin needed; server binaries are installed via Mason
- **Mason** for managing DAP adapters, linters, and formatters
- **LSP Support** for:
  - C / C++ (`clangd`)
  - Lua (`lua_ls`)
  - Python (`pyright`)
  - Rust (`rust-analyzer`)
- **C++ Development Tools**:
  - Out-of-class definition and Rule of 3/5 generation via **nvim-treesitter-cpp-tools**
  - Native header/source file switching via `clangd`
  - AST, type hierarchy, symbol info, and memory usage via **clangd_extensions**
- Fuzzy finding for fast file and buffer navigation (selected automatically per OS, same keymaps):
  - Linux/macOS: **Telescope** (with native FZF speedup, requires `make`)
  - Windows: **fzf-lua**
- **blink.cmp** for autocompletion
- **Nerd Fonts auto-install**
- **Debug Adapter Protocol (DAP)** for C/C++, Rust, and Python with `nvim-dap` + `nvim-dap-ui`
- **Automatic tool installation** (LSP servers + stylua, clang-format, ruff, prettier) via Mason Tool Installer
- **neo-tree** file explorer
- **Treesitter** for advanced syntax highlighting and code structure
- **treesitter-context** sticky header — shows the enclosing scope at the top, `[x` jumps to it
- **treesitter-textobjects** — text objects (`af`/`if`, `ac`/`ic`, `aa`/`ia`) and motions (`[f`/`]f`, `[k`/`]k`)
- **FASTBuild** (`.bff`) support via custom tree-sitter parser with query-based syntax highlighting
- **conform.nvim** for multi-language formatting (`clang-format`, `stylua`, `ruff`, `rustfmt`, `prettier`)
- **overseer** task runner (build/run tasks from inside Neovim)
- **trouble** — diagnostics, symbols, and quickfix lists in a single UI
- **aerial** — code outline (toggle with `<leader>a`)
- **which-key** — keybinding hints, including a buffer-local view (`<leader>?`)
- **gitsigns** for inline Git blame and hunk management
- **vim-fugitive + diffview** for advanced Git integration
- **lualine** statusline
- **catppuccin** theme (Mocha flavor)
- **Markdown rendering** inside Neovim via `render-markdown.nvim` (icons, borders, tables, callouts)
- Works seamlessly on:
  - Windows 11
  - Linux (Ubuntu, Fedora, Arch, etc.)
- Fully portable — clone repo, run installer, done!

---

# 🪟 Windows installation

Requires PowerShell 7+.

```powershell
git clone https://github.com/mlawski/nvimSetup
cd nvimSetup
powershell -ExecutionPolicy Bypass -File install_windows.ps1
```

This will:
- create a symlink at `%LOCALAPPDATA%\nvim` -> `nvimSetup\nvim`
- install the required tools via Scoop (if available) — see `install_windows.ps1` for the full list (notable: the tree-sitter CLI, needed to compile parsers)
- remove the legacy `tree-sitter-fastbuild` query junction (nvim-treesitter now installs the queries itself from the grammar repo)
- prepare Neovim for first launch

Then run:
```
nvim
```

`Lazy.nvim` will automatically install all plugins.

# 🐧 Linux installation
```bash
git clone https://github.com/mlawski/nvimSetup
cd nvimSetup
chmod +x install_linux.sh
./install_linux.sh
```
- installs the required tools — see `install_linux.sh` for the full list (notable: the Rust toolchain + cargo-built tree-sitter CLI, needed to compile parsers)
- removes the legacy `tree-sitter-fastbuild` query symlinks (nvim-treesitter now installs the queries itself from the grammar repo)

Once the installer finishes, simply run:
```
nvim
```
`lazy.nvim` will automatically bootstrap itself and install all required plugins.

---

## 🔧 Requirements

- **Neovim** 0.11+ (required — the LSP configs use the built-in `vim.lsp.config` / `vim.lsp.enable` API)
- **Git**
- A **Nerd Font** compatible terminal (e.g., JetBrainsMono Nerd Font)
- **tree-sitter CLI ≥ 0.26.1** (cargo build — not npm, not the distro package, which lags behind) and a **C compiler** — required to compile tree-sitter parsers on first run / `:TSUpdate`. The Linux installer builds it via `cargo install tree-sitter-cli --locked` (latest stable); Windows installs it via Scoop.
- **Rust toolchain** (`rustup` / `cargo`) — hard dependency: builds the tree-sitter CLI on Linux (the installer installs rustup when missing) and is also used for Rust development (builds, clippy, `rustfmt`)

> **Upgrading from an older setup?** If you previously installed tree-sitter via your distro package manager, remove it (`apt remove tree-sitter-cli` / `dnf remove tree-sitter` / `pacman -R tree-sitter-cli`) so it doesn't shadow `~/.cargo/bin/tree-sitter` — check with `which -a tree-sitter`. The Linux installer offers to remove it during setup (you can also keep it if `~/.cargo/bin` comes first on PATH).

---

## ⌨️ Keybindings

**Note:** The `<leader>` key is set to `Space`.

**Note:** The `<leader>f*` finder keymaps use Telescope on Linux/macOS and fzf-lua on Windows.

### General & Navigation
| Action | Key |
| :--- | :--- |
| Find files | `<leader>ff` |
| Live grep | `<leader>fg` |
| Buffers | `<leader>fb` |
| Help tags | `<leader>fh` |
| Recent files | `<leader>fo` |
| Grep string under cursor | `<leader>fw` |
| Workspace diagnostics | `<leader>fd` |
| Toggle Neotree | `<leader>e` |
| Next buffer | `<Tab>` |
| Previous buffer | `<S-Tab>` |
| Close buffer | `<leader>cc` |
| Open Yazi at current file | `<leader>-` |
| Open Yazi in working directory | `<leader>cw` |
| Toggle/resume Yazi | `<C-Up>` |
| Show buffer-local keymaps (which-key) | `<leader>?` |

### LSP & Diagnostics
| Action | Key |
| :--- | :--- |
| LSP Hover | `K` |
| Go to Definition | `gd` |
| Go to References | `gr` |
| Go to Implementation | `gi` |
| Rename symbol | `<leader>rn` |
| Code Action | `<leader>ca` |
| Format buffer | `<leader>f` |
| Show Diagnostic float | `<leader>d` |
| Prev Diagnostic | `[d` |
| Next Diagnostic | `]d` |
| Switch source/header (.h/.cpp) | `<leader>lh` |
| Toggle inlay hints | `<leader>ih` |

### Completion (blink.cmp)
| Action | Key |
| :--- | :--- |
| Accept suggestion | `<CR>` or `<Tab>` |
| Next suggestion | `<C-n>` / `<Down>` |
| Previous suggestion | `<C-p>` / `<Up>` |
| Trigger completion | `<C-Space>` |
| Cancel completion | `<C-e>` |
| Signature help | `<C-k>` |

All insert-mode. When a snippet with tab-stops is active, `<Tab>` / `<S-Tab>` jump between tab-stops instead.

### C++ Tools
| Action | Key | Mode |
| :--- | :--- | :--- |
| Generate out-of-class definition | `<leader>cpd` | Visual |
| Implement pure virtual functions | `<leader>cpc` | Normal |
| Generate Rule of 3 | `<leader>c3` | Visual |
| Generate Rule of 5 | `<leader>c5` | Visual |
| Show AST (line/selection) | `<leader>cx` | Normal + Visual |
| Type hierarchy | `<leader>ct` | Normal |
| Symbol info | `<leader>ci` | Normal |
| Memory usage | `<leader>cm` | Normal |

### Treesitter
| Action | Key | Mode |
| :--- | :--- | :--- |
| Jump to enclosing context (sticky header) | `[x` | Normal |
| Text object: function | `af` / `if` | Visual / operator-pending |
| Text object: class | `ac` / `ic` | Visual / operator-pending |
| Text object: parameter | `aa` / `ia` | Visual / operator-pending |
| Next / previous function | `]f` / `[f` | Normal / Visual / operator-pending |
| Next / previous class | `]k` / `[k` | Normal / Visual / operator-pending |

### Tools (Overseer, Trouble, Aerial)
| Action | Key |
| :--- | :--- |
| Overseer: Run task | `<leader>or` |
| Overseer: Toggle task list | `<leader>ot` |
| Overseer: Task action | `<leader>oa` |
| Trouble: Workspace diagnostics | `<leader>xx` |
| Trouble: Buffer diagnostics | `<leader>xb` |
| Trouble: Symbols | `<leader>xs` |
| Trouble: LSP defs/refs | `<leader>xr` |
| Trouble: Quickfix list | `<leader>xq` |
| Aerial: Toggle outline | `<leader>a` |
| Aerial: Floating nav | `<leader>A` |

### Git & Diffview
| Action | Key |
| :--- | :--- |
| Git status | `<leader>gs` |
| Git commit | `<leader>gc` |
| Git push | `<leader>gp` |
| Git blame | `<leader>gb` |
| Git diff split | `<leader>gf` |
| Open Diffview | `<leader>dv` |
| Close Diffview | `<leader>dc` |
| File history | `<leader>dh` |

### Debug (DAP)
| Action | Key |
| :--- | :--- |
| Start/Continue | `F5` |
| Step over | `F10` |
| Step into | `F11` |
| Step out | `F12` |
| Toggle breakpoint | `<leader>db` |
| Conditional breakpoint | `<leader>dBe` |
| Hit condition breakpoint | `<leader>dBc` |
| Pause | `<leader>dp` |
| Terminate | `<leader>dD` |
| Toggle DAP UI | `<leader>dd` |

### Markdown
| Action | Key |
| :--- | :--- |
| Toggle rendering (raw/rendered) | `<leader>mp` |
| Preview (rendered buffer to the side) | `<leader>md` |

---

## 🛠️ LSP Support

### C / C++
Uses `clangd` (with `--background-index`, `--clang-tidy`, `--header-insertion=iwyu`, `--completion-style=detailed`, `--function-arg-placeholders`) for diagnostics, completion, and source/header navigation. Format with `<leader>f` (conform → `clang-format`). Inlay hints are enabled by default; toggle with `<leader>ih`.

### Lua
Uses `lua_ls` (Lua Language Server). Format with `<leader>f` (conform → `stylua`).

### Python
Uses `pyright` for type checking and IntelliSense. Format with `<leader>f` (conform → `ruff`).

### Rust
Uses `rust-analyzer` for diagnostics, completion, and refactoring (with clippy checks on save). Format with `<leader>f` (conform → `rustfmt`); `rustfmt` ships with the Rust toolchain (install via `rustup component add rustfmt`; it is not installed by Mason).

### FASTBuild (`.bff`)
Syntax highlighting powered by a custom tree-sitter parser (`mlawski/tree-sitter-fastbuild`, revision-pinned in `nvim/lua/plugins.lua`). Parser and queries are installed automatically on first launch / `:TSUpdate` — the queries are copied from the same revision-pinned repo, so they always match the grammar.

---

## 🧪 First Launch & Setup

1. Run `nvim`.
2. Wait for `lazy.nvim` and `mason-tool-installer` to finish downloading plugins, LSP server binaries, and formatters.
3. Restart Neovim to ensure everything is loaded correctly.

---

## 🐞 Troubleshooting

### Symlink Errors
Ensure the symlink points to your `nvimSetup/nvim` directory:
- **Linux:** `ls -l ~/.config/nvim`
- **Windows:** `Get-Item $env:LOCALAPPDATA\nvim`

### Fonts
If icons look broken or squares appear -> configure your terminal emulator to use **JetBrainsMono Nerd Font** (or any compatible Nerd Font).

### LSP Errors
LSP servers (`clangd`, `lua_ls`, `rust-analyzer`, `pyright`) are installed by Mason on first run (see `ensure_installed` in `nvim/lua/plugins.lua`). If one is missing, run `:MasonToolsInstall` to install/update tools, then check status with `:checkhealth vim.lsp`.
