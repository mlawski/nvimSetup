return {
    -- Lazy
    {
        "folke/lazy.nvim",
        lazy = false,
        priority = 1000,
    },

    -- Colorscheme
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = false,
        priority = 1000,
        config = function()
            local ok, catppuccin = pcall(require, "catppuccin")
            if not ok then
                vim.notify("Catppuccin not installed. Run :Lazy sync", vim.log.levels.WARN)
                return
            end

            catppuccin.setup {
                flavour = "mocha", -- latte, frappe, macchiato, mocha
                transparent_background = false,
                integration = {
                    bufferline = true,
                }
            }

            local ok_colorscheme = pcall(vim.cmd.colorscheme, "catppuccin")
            if not ok_colorscheme then
                vim.notify("Failed to load catppuccin colorscheme", vim.log.levels.ERROR)
            end
        end,
    },

    -- Bufferline
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = { "nvim-tree/nvim-web-devicons"},
        config = function ()
            require("bufferline").setup {}
        end,
    },

    -- Neo-tree
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        },
        config = function()
            require("neo-tree").setup {
                window = {
                    position = "float",
                    -- Float size is optional: neo-tree defaults to width=60,
                    -- height=80%. Override with:
                    -- popup = { size = { width = 30, height = "80%" } },
                },
                filesystem = {
                    follow_current_file = {
                        enabled = true,
                    },
                    filtered_items = {
                        visible = true, -- show hidden
                        hide_dotfiles = false,
                        hide_gitignored = false,
                    },
                },
            }
        end,
    },

    -- Yazi file manager (enabled only where the yazi binary is installed)
    {
        "mikavilpas/yazi.nvim",
        version = "*",
        cond = vim.fn.executable("yazi") == 1,
        event = "VeryLazy",
        dependencies = {
            { "nvim-lua/plenary.nvim", lazy = true },
        },
        opts = {
            open_for_directories = false,
            keymaps = { show_help = "<f1>" },
        },
    },

    -- Fuzzy finder: fzf-lua on Windows (telescope-fzf-native needs make), Telescope elsewhere
    {
        "ibhagwan/fzf-lua",
        cond = vim.fn.has "win32" == 1,
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            fzf_opts = {
                ["--layout"] = "reverse",
            },
        },
    },

    {
        "nvim-telescope/telescope.nvim",
        cond = vim.fn.has "win32" == 0,
        dependencies = {
            "nvim-lua/plenary.nvim",
            {
                "nvim-telescope/telescope-fzf-native.nvim",
                build = "make",
            },
        },
        config = function()
            local telescope = require("telescope")
            telescope.setup {}
            telescope.load_extension("fzf")
        end,
    },

    -- Git: Fugitive
    {
        "tpope/vim-fugitive",
    },

    -- Git: Diffview
    {
        "sindrets/diffview.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    -- Treesitter
    -- Uses the rewritten `main` branch: no `nvim-treesitter.configs` module and
    -- no lazy-loading support. Highlighting/indent are enabled per FileType below.
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local parsers = {
                "lua",
                "vim",
                "vimdoc",
                "c",
                "cpp",
                "python",
                "rust",
                "markdown",
                "markdown_inline",
                "fastbuild",
            }

            -- Register FASTBuild as a custom parser (bypasses the "supported languages" list)
            vim.api.nvim_create_autocmd("User", {
                pattern = "TSUpdate",
                callback = function()
                    require("nvim-treesitter.parsers").fastbuild = {
                        install_info = {
                            url = "https://github.com/mlawski/tree-sitter-fastbuild.git",
                            branch = "main",
                            -- Bump the pin to rebuild the parser (and refresh the
                            -- queries copied from the same repo) on :TSUpdate.
                            revision = "24ab6cd58699139cb2fda476808ff58f7010fe81",
                            queries = "queries/fastbuild",
                            files = { "src/parser.c", "src/scanner.c" },
                            generate_requires_npm = false,
                            requires_generate_from_grammar = false,
                        },
                    }
                end,
            })

            -- `tree-sitter build` defaults to MSVC cl.exe on Windows, which is only on
            -- PATH inside a VS dev shell. Fall back to gcc (MinGW ships its own C
            -- headers) or clang.
            if vim.fn.has "win32" == 1 and vim.env.CC == nil and vim.fn.executable "cl" == 0 then
                for _, cc in ipairs { "gcc", "clang" } do
                    if vim.fn.executable(cc) == 1 then
                        vim.env.CC = cc
                        break
                    end
                end
            end

            -- Installs only missing parsers (async, no-op when already installed)
            require("nvim-treesitter").install(parsers)

            local function enable(buf)
                local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
                if not lang or not vim.tbl_contains(parsers, lang) then
                    return
                end
                if pcall(vim.treesitter.start, buf, lang) then
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    enable(args.buf)
                end,
            })

            -- After install/update finishes, enable for buffers that were
            -- already open (first run: parsers may not have been ready yet).
            -- Runs after the fastbuild registration autocmd above (FIFO order).
            vim.api.nvim_create_autocmd("User", {
                pattern = "TSUpdate",
                callback = function()
                    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                        if vim.api.nvim_buf_is_loaded(buf) then
                            enable(buf)
                        end
                    end
                end,
            })
        end,
    },

    -- Sticky header showing the enclosing function/class/namespace
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            max_lines = 3,
            multiline_threshold = 1,
        },
    },

    -- Syntax-aware text objects and motions (keymaps in keymaps.lua)
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            select = { lookahead = true },
            move = { set_jumps = true },
        },
    },

    -- Completion (loaded eagerly: lsp.lua needs its capabilities at startup)
    {
        "saghen/blink.cmp",
        -- v2 needs this companion package (fuzzy matching + shared runtime)
        dependencies = { "saghen/blink.lib" },
        lazy = false,
        -- Build the Rust fuzzy-matcher library on install/update. pwait()
        -- swallows failures so machines without a Rust toolchain still get
        -- the working Lua fallback (with a startup tip).
        build = function()
            require("blink.cmp").build():pwait()
        end,
        -- Keymaps: "super-tab" preset makes Tab accept the highlighted item
        -- (and jump snippet tab-stops when a snippet is active), plus
        -- Enter-to-accept to match the VS Code/Zed convention.
        opts = {
            keymap = {
                preset = "super-tab",
                ["<CR>"] = { "select_and_accept", "fallback" },
            },
            -- Show function signature/parameter docs while typing arguments
            signature = { enabled = true },
        },
    },

    -- LSP server configs are defined in nvim/lua/lsp.lua (vim.lsp.enable).
    -- This Neovim build ships no built-in server defaults, so Mason installs
    -- the server binaries below alongside the formatters.
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end,
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        config = function()
            require("mason-tool-installer").setup {
                ensure_installed = {
                    -- LSP servers (binaries used by the configs in nvim/lua/lsp.lua)
                    "lua-language-server",
                    "clangd",
                    "pyright",
                    "rust-analyzer",
                    -- Formatters
                    "stylua",
                    "clang-format",
                    "ruff",
                    "prettier",
                    -- rustfmt is intentionally NOT installed via Mason: it was
                    -- removed from the mason-registry, and requesting it makes
                    -- mason-tool-installer error on startup. It ships with the
                    -- Rust toolchain instead — install via `rustup component add rustfmt`.
                },
                auto_update = false,
                run_on_start = true,
            }
        end,
    },

    -- gitsigns
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("gitsigns").setup()
        end,
    },

    -- lualine
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "catppuccin" },
        config = function()
            require("lualine").setup {
                options = {
                    theme = "auto",
                },
            }
        end,
    },

    -- conform (formatting)
    {
        "stevearc/conform.nvim",
        config = function()
            require("conform").setup {
                formatters_by_ft = {
                    lua = { "stylua" },
                    cpp = { "clang-format" },
                    c = { "clang-format" },
                    python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
                    rust = { "rustfmt" },
                    markdown = { "prettier" },
                    json = { "prettier" },
                    yaml = { "prettier" },
                    html = { "prettier" },
                    css = { "prettier" },
                    javascript = { "prettier" },
                    typescript = { "prettier" },
                },
                -- Disabled for now: needs a guard so third-party/vendored files
                -- outside our own code are not reformatted on save.
                -- format_on_save = {
                --     timeout_ms = 1000,
                --     lsp_format = "fallback",
                -- },
            }
        end,
    },

    -- autopairs
    {
        "windwp/nvim-autopairs",
        config = function()
            require("nvim-autopairs").setup()
        end,
    },

    -- MarkdownPreview
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
        ft = "markdown",
        opts = {},
    },

    -- DAP adapters via Mason
    {
        "jay-babu/mason-nvim-dap.nvim",
        dependencies = { "williamboman/mason.nvim" },
        config = function()
            require("mason-nvim-dap").setup {
                ensure_installed = { "codelldb", "python" },
                handlers = {},
            }
        end,
    },

    -- DAP core
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "nvim-neotest/nvim-nio",
            "rcarriga/nvim-dap-ui",
            "theHamsta/nvim-dap-virtual-text",
        },
        config = function()
            local dap = require("dap")
            local dapui = require("dapui")

            dapui.setup {}
            require("nvim-dap-virtual-text").setup { commented = true }

            -- Lua
            dap.adapters.nlua = function(callback, config)
                callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or "8086" })
            end
            dap.configurations.lua = {
                {
                    type = "nlua",
                    request = "attach",
                    name = "Attach to running Neovim instance",
                    port = 8086,
                },
            }

            -- C/C++
            dap.adapters.codelldb = {
                type = "server",
                port = "${port}",
                executable = {
                    command = (function()
                        local p = vim.fn.exepath("codelldb")
                        if p ~= "" then
                            return p
                        end
                        local exe = vim.fn.has "win32" == 1 and "codelldb.cmd" or "codelldb"
                        return vim.fn.stdpath "data" .. "/mason/bin/" .. exe
                    end)(),
                    args = { "--port", "${port}" },
                },
            }

            -- GDB
            dap.adapters.gdb = {
                id = "gdb",
                type = "executable",
                command = "gdb",
                args = { "--quiet", "--interpreter=dap" },
            }

            for _, lang in ipairs({ "c", "cpp", "rust" }) do
                dap.configurations[lang] = {
                    {
                        type = "codelldb",
                        request = "launch",
                        name = "Debug exe",
                        program = function()
                            local path = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                            return #path > 0 and path or nil
                        end,
                        cwd = "${workspaceFolder}",
                    },
                    {
                        type = "codelldb",
                        request = "attach",
                        name = "Attach to process",
                        processId = require("dap.utils").pick_process,
                        cwd = "${workspaceFolder}",
                    },
                }
            end

        end,
    },

    -- Task runner: build/run tasks with output -> quickfix (make, cmake, cargo, shell, tasks.json, ...)
    -- All plugins below lazy-load on their commands; keymaps live in keymaps.lua.
    {
        "stevearc/overseer.nvim",
        cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen", "OverseerTaskAction", "OverseerShell" },
        opts = {},
    },

    -- CMake integration (configure/build/run targets). Enable when a project needs it.
    -- {
    --     "Civitasv/cmake-tools.nvim",
    --     dependencies = { "nvim-lua/plenary.nvim" },
    --     ft = { "c", "cpp", "cmake" },
    --     opts = {},
    -- },

    -- Diagnostics / references / symbols / quickfix in a nicer list
    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        opts = {},
    },

    -- Code outline (classes, functions, members) from LSP / treesitter
    {
        "stevearc/aerial.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
        cmd = { "AerialToggle", "AerialNavToggle" },
        opts = {
            layout = { default_direction = "prefer_right" },
        },
    },

    -- Popup with available keybindings after pressing a prefix (e.g. <leader>)
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            spec = {
                { "<leader>f", group = "Find" },
                { "<leader>g", group = "Git" },
                { "<leader>d", group = "Debug / Diff" },
                { "<leader>c", group = "Code / C++" },
                { "<leader>o", group = "Overseer (tasks)" },
                { "<leader>x", group = "Trouble" },
                { "<leader>m", group = "Markdown" },
                { "<leader>l", group = "LSP" },
            },
        },
    },

    -- clangd extras: AST view, type hierarchy, symbol info, memory usage
    {
        "p00f/clangd_extensions.nvim",
        ft = { "c", "cpp" },
        -- keymaps in keymaps.lua are global; `cmd` makes the plugin load on
        -- first command use in non-C buffers (E492 otherwise)
        cmd = { "ClangdAST", "ClangdTypeHierarchy", "ClangdSymbolInfo", "ClangdMemoryUsage" },
        opts = {},
    },

    -- C++ Assist (generate definition from declaration and vice versa)
    {
        "Badhi/nvim-treesitter-cpp-tools",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        ft = { "cpp", "c" },
        -- keymaps in keymaps.lua are global; `cmd` makes the plugin load on
        -- first command use in non-C buffers (E492 otherwise)
        cmd = { "TSCppImplWrite", "TSCppMakeConcreteClass", "TSCppRuleOf3", "TSCppRuleOf5" },
        config = function()
            require("nt-cpp-tools").setup({
                preview = {
                    quit = "q", -- Key to exit the preview
                    accept = "<Tab>", -- Key to accept the generated code
                },
                header_extension = "h",
                source_extension = "cpp",
                custom_define_class_function_commands = {
                    TSCppImplWrite = {
                        output_handle = require("nt-cpp-tools.output_handlers").get_add_to_cpp(),
                    },
                },
            })
        end,
    },

}
