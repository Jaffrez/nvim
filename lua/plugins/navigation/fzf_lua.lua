local fzf = require("fzf-lua")

fzf.setup({
    fzf_colors = true,
    ui_select = {},
    winopts = {
        height = 0.75,
        width = 0.4,
        border = "none",
        preview = {
            hidden = true,
        },
        on_create = function(args)
            vim.wo[args.winid].sidescrolloff = 0
        end,
    },
    files = {
        cwd_prompt = false,
        prompt = "Find Files> ",
        formatter = "path.filename_first",
    },
    buffers = {
        prompt = "Find Buffers> ",
    },
    grep = {
        prompt = "Grep> ",
        winopts = {
            width = 0.8,
        },
    },
    lsp = {
        winopts = {
            width = 0.6,
        },
    },
})

vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find Files" })
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Find Buffers" })
vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Find Text" })
vim.keymap.set("n", "<leader>fw", fzf.grep_cword, { desc = "Find Word" })
vim.keymap.set("x", "<leader>fw", fzf.grep_visual, { desc = "Find Selection" })
vim.keymap.set("n", "<leader>fh", fzf.helptags, { desc = "Find Help" })
vim.keymap.set("n", "<leader>fk", fzf.keymaps, { desc = "Find Keymaps" })
vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Find: Document Symbols" })
vim.keymap.set("n", "<leader>fS", fzf.lsp_live_workspace_symbols, { desc = "Find: Workspace Symbols" })
vim.keymap.set("n", "<leader>fd", fzf.diagnostics_document, { desc = "Find: Document Diagnostics" })
vim.keymap.set("n", "<leader>fD", fzf.diagnostics_workspace, { desc = "Find: Workspace Diagnostics" })
