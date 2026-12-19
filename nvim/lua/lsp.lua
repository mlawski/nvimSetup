-- ============================
--  LSP CONFIG (Neovim 0.11+)
-- ============================

-- 1. Capabilities integration with blink.cmp (loaded eagerly via lazy = false)
local capabilities = require("blink.cmp").get_lsp_capabilities()

-- 2. on_attach – buffer-local keymaps
local on_attach = function(client, bufnr)
    local opts = { noremap = true, silent = true, buffer = bufnr }

    if client:supports_method("textDocument/inlayHint") then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        vim.keymap.set("n", "<leader>ih", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = bufnr }, { bufnr = bufnr })
        end, { noremap = true, silent = true, buffer = bufnr, desc = "LSP: Toggle inlay hints" })
    end

    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

    vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

    -- Format via conform (clang-format, stylua, ruff, ...), LSP as fallback
    vim.keymap.set({ "n", "v" }, "<leader>f", function()
        require("conform").format { async = true, lsp_format = "fallback" }
    end, opts)

    -- Clangd: Switch between source and header (.cpp / .h)
    vim.keymap.set("n", "<leader>lh", function()
        local params = { uri = vim.uri_from_bufnr(0) }
        vim.lsp.buf_request(0, "textDocument/switchSourceHeader", params, function(err, result)
            if err then
                vim.notify(err.message, vim.log.levels.ERROR)
                return
            end
            if not result then
                vim.notify("No corresponding source/header found", vim.log.levels.WARN)
                return
            end
            vim.cmd("edit " .. vim.uri_to_fname(result))
        end)
    end, {
        noremap = true,
        silent = true,
        buffer = bufnr,
        desc = "LSP: Switch source/header (.h/.cpp)",
    })
end

-- 3. Binary resolver – prefer a server found on PATH, fall back to Mason's bin dir
local function resolve_bin(name)
    local path = vim.fn.exepath(name)
    if path ~= "" then
        return path
    end
    local exe = vim.fn.has "win32" == 1 and (name .. ".cmd") or name
    return vim.fn.stdpath("data") .. "/mason/bin/" .. exe
end

-- 4. Server configurations
-- This Neovim build ships no built-in server defaults, so cmd/filetypes/root
-- markers are defined explicitly here. Binaries come from Mason (see plugins.lua).
vim.lsp.config("lua_ls", {
    cmd = { resolve_bin("lua-language-server") },
    filetypes = { "lua", "luau" },
    root_markers = { ".luacheckrc", ".git" },
    capabilities = capabilities,
    on_attach = on_attach,
    settings = {
        Lua = {
            diagnostics = { globals = { "vim" } },
        },
    },
})

vim.lsp.config("clangd", {
    cmd = {
        resolve_bin("clangd"),
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--function-arg-placeholders=1",
    },
    filetypes = { "c", "cpp", "objcpp", "cuda" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".git" },
    capabilities = capabilities,
    on_attach = on_attach,
})

vim.lsp.config("pyright", {
    cmd = { resolve_bin("pyright-langserver"), "--stdio" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "requirements.txt", "setup.py", "pyrightconfig.json", ".git" },
    capabilities = capabilities,
    on_attach = on_attach,
})

vim.lsp.config("rust_analyzer", {
    cmd = { resolve_bin("rust-analyzer") },
    filetypes = { "rust" },
    root_markers = { "rust-project.json", "Cargo.toml", ".git" },
    capabilities = capabilities,
    on_attach = on_attach,
    settings = {
        ["rust_analyzer"] = {
            cargo = {
                allFeatures = true,
            },
            checkOnSave = {
                command = "clippy",
            },
        },
    },
})

-- 5. Enable servers
vim.lsp.enable({ "lua_ls", "clangd", "pyright", "rust_analyzer" })
