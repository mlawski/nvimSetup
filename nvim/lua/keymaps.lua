-- ============================
--  GLOBAL KEYMAPS
-- ============================

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Fuzzy finder: fzf-lua on Windows, Telescope elsewhere (see plugins.lua)
if vim.fn.has "win32" == 1 then
    local fzf = require "fzf-lua"
    map("n", "<leader>ff", fzf.files, { desc = "fzf: Find files", silent = true })
    map("n", "<leader>fg", fzf.live_grep, { desc = "fzf: Live grep", silent = true })
    map("n", "<leader>fb", fzf.buffers, { desc = "fzf: Buffers", silent = true })
    map("n", "<leader>fh", fzf.helptags, { desc = "fzf: Help tags", silent = true })
    map("n", "<leader>fo", fzf.oldfiles, { desc = "fzf: Recent files", silent = true })
    map("n", "<leader>fw", fzf.grep_cword, { desc = "fzf: Grep string under cursor", silent = true })
    map("n", "<leader>fd", fzf.diagnostics_workspace, { desc = "fzf: Workspace diagnostics", silent = true })
else
    local builtin = require "telescope.builtin"
    map("n", "<leader>ff", builtin.find_files, { desc = "Telescope: Find files", silent = true })
    map("n", "<leader>fg", builtin.live_grep, { desc = "Telescope: Live grep", silent = true })
    map("n", "<leader>fb", builtin.buffers, { desc = "Telescope: Buffers", silent = true })
    map("n", "<leader>fh", builtin.help_tags, { desc = "Telescope: Help tags", silent = true })
    map("n", "<leader>fo", builtin.oldfiles, { desc = "Telescope: Recent files", silent = true })
    map("n", "<leader>fw", builtin.grep_string, { desc = "Telescope: Grep string under cursor", silent = true })
    map("n", "<leader>fd", builtin.diagnostics, { desc = "Telescope: Workspace diagnostics", silent = true })
end

-- neo-tree
map("n", "<leader>e", ":Neotree toggle<CR>", opts)

-- Yazi (only where the yazi binary is installed, see plugins.lua)
if vim.fn.executable "yazi" == 1 then
    map({ "n", "v" }, "<leader>-", "<cmd>Yazi<cr>", { desc = "Yazi: Open at current file" })
    map("n", "<leader>cw", "<cmd>Yazi cwd<cr>", { desc = "Yazi: Open in working directory" })
    map("n", "<c-up>", "<cmd>Yazi toggle<cr>", { desc = "Yazi: Toggle/resume last session" })
end

-- buffers
map("n", "<Tab>", ":bnext<CR>", opts)
map("n", "<S-Tab>", ":bprevious<CR>", opts)
map("n", "<leader>cc", ":bd<CR>", { desc = "Close buffer", noremap = true, silent = true })

-- Fugitive
map("n", "<leader>gs", ":G<CR>", { desc = "Git status" }, opts)
map("n", "<leader>gc", ":G commit<CR>", { desc = "Git commit" }, opts)
map("n", "<leader>gp", ":G push<CR>", { desc = "Git push" }, opts)
map("n", "<leader>gb", ":G blame<CR>", { desc = "Git blame" }, opts)
map("n", "<leader>gf", ":Gdiffsplit<CR>", { desc = "Git diff split" }, opts)

-- Diffview
map("n", "<leader>dv", ":DiffviewOpen<CR>", { desc = "Open Diffview" }, opts)
map("n", "<leader>dc", ":DiffviewClose<CR>", { desc = "Close Diffview" }, opts)
map("n", "<leader>dh", ":DiffviewFileHistory<CR>", { desc = "File history" }, opts)

-- render-markdown
map("n", "<leader>mp", function() require("render-markdown").toggle() end, { desc = "render-markdown: Toggle rendering" })
map("n", "<leader>md", function() require("render-markdown").preview() end, { desc = "render-markdown: Preview" })

-- ============================
--  C++ TOOLS
-- ============================

-- nvim-treesitter-cpp-tools
map("v", "<leader>cpd", ":TSCppImplWrite<CR>", { desc = "C++: Generate out-of-class definition", silent = true })
map("n", "<leader>cpc", ":TSCppMakeConcreteClass<CR>", { desc = "C++: Implement pure virtual functions", silent = true })
map("v", "<leader>c3", ":TSCppRuleOf3<CR>", { desc = "C++: Generate Rule of 3", silent = true })
map("v", "<leader>c5", ":TSCppRuleOf5<CR>", { desc = "C++: Generate Rule of 5", silent = true })

-- clangd_extensions (C/C++ buffers only)
map({ "n", "x" }, "<leader>cx", ":ClangdAST<CR>", { desc = "clangd: Show AST (line/selection)", silent = true })
map("n", "<leader>ct", "<cmd>ClangdTypeHierarchy<cr>", { desc = "clangd: Type hierarchy" })
map("n", "<leader>ci", "<cmd>ClangdSymbolInfo<cr>", { desc = "clangd: Symbol info" })
map("n", "<leader>cm", "<cmd>ClangdMemoryUsage<cr>", { desc = "clangd: Memory usage" })

-- ============================
--  TREESITTER
-- ============================

-- Sticky context: jump up to the enclosing function/class shown at the top
map("n", "[x", function()
    require("treesitter-context").go_to_context(vim.v.count1)
end, { desc = "Jump to context (enclosing scope)" })

-- Text objects: e.g. daf (delete function), vic (select class body), cia (change parameter)
local textobjects = {
    { "af", "@function.outer", "function" },
    { "if", "@function.inner", "function body" },
    { "ac", "@class.outer", "class" },
    { "ic", "@class.inner", "class body" },
    { "aa", "@parameter.outer", "parameter" },
    { "ia", "@parameter.inner", "parameter (inner)" },
}
for _, o in ipairs(textobjects) do
    map({ "x", "o" }, o[1], function()
        require("nvim-treesitter-textobjects.select").select_textobject(o[2], "textobjects")
    end, { desc = "TS: " .. o[3] })
end

-- Motions between functions/classes
local motions = {
    { "]f", "goto_next_start", "@function.outer", "Next function" },
    { "[f", "goto_previous_start", "@function.outer", "Previous function" },
    { "]k", "goto_next_start", "@class.outer", "Next class" },
    { "[k", "goto_previous_start", "@class.outer", "Previous class" },
}
for _, m in ipairs(motions) do
    map({ "n", "x", "o" }, m[1], function()
        require("nvim-treesitter-textobjects.move")[m[2]](m[3], "textobjects")
    end, { desc = "TS: " .. m[4] })
end

-- ============================
--  TOOLS (overseer, trouble, aerial, which-key)
-- ============================

-- Overseer (tasks)
map("n", "<leader>or", "<cmd>OverseerRun<cr>", { desc = "Overseer: Run task" })
map("n", "<leader>ot", "<cmd>OverseerToggle<cr>", { desc = "Overseer: Toggle task list" })
map("n", "<leader>oa", "<cmd>OverseerTaskAction<cr>", { desc = "Overseer: Task action" })

-- Trouble
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Trouble: Workspace diagnostics" })
map("n", "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Trouble: Buffer diagnostics" })
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Trouble: Symbols" })
map("n", "<leader>xr", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", { desc = "Trouble: LSP defs/refs" })
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Trouble: Quickfix list" })

-- Aerial (code outline)
map("n", "<leader>a", "<cmd>AerialToggle<cr>", { desc = "Aerial: Toggle outline" })
map("n", "<leader>A", "<cmd>AerialNavToggle<cr>", { desc = "Aerial: Floating nav" })

-- which-key
map("n", "<leader>?", function()
    require("which-key").show { global = false }
end, { desc = "Buffer-local keymaps" })

-- ============================
--  DAP (Debug)
-- ============================

map("n", "<F5>", function() require("dap").continue() end, { desc = "DAP: Continue" })
map("n", "<F10>", function() require("dap").step_over() end, { desc = "DAP: Step over" })
map("n", "<F11>", function() require("dap").step_into() end, { desc = "DAP: Step into" })
map("n", "<F12>", function() require("dap").step_out() end, { desc = "DAP: Step out" })
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "DAP: Toggle breakpoint" })
map("n", "<leader>dBe", function()
    require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "DAP: Conditional breakpoint" })
map("n", "<leader>dBc", function()
    require("dap").set_breakpoint(nil, nil, vim.fn.input("Hit condition: "))
end, { desc = "DAP: Hit condition breakpoint" })
map("n", "<leader>dp", function() require("dap").pause() end, { desc = "DAP: Pause" })
map("n", "<leader>dD", function() require("dap").terminate() end, { desc = "DAP: Terminate" })
map("n", "<leader>dd", function() require("dapui").toggle() end, { desc = "DAP: Toggle UI" })

-- DAP UI auto-open/close on session start/end
vim.api.nvim_create_autocmd("User", {
    pattern = "DapSessionStarted",
    callback = function()
        require("dapui").open()
    end,
})
vim.api.nvim_create_autocmd("User", {
    pattern = "DapSessionEnded",
    callback = function()
        require("dapui").close()
    end,
})
