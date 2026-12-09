local gitsigns = require("gitsigns")

gitsigns.setup({
    signcolumn = false,
    numhl = false,
    linehl = false,
    word_diff = false,

    attach_to_untracked = true,

    -- Current line blame
    current_line_blame = true,

    current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        virt_text_priority = 0,
        delay = 300,
        ignore_whitespace = true,
    },

    current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",

    -- Preview window
    preview_config = {
        border = "rounded",
        style = "minimal",
        relative = "cursor",
        row = 0,
        col = 1,
    },

    on_attach = function(bufnr)
        -- Navigation
        vim.keymap.set("n", "[h", function()
            gitsigns.nav_hunk("prev")
        end, {
            buffer = bufnr,
            desc = "Previous Hunk",
        })

        vim.keymap.set("n", "]h", function()
            gitsigns.nav_hunk("next")
        end, {
            buffer = bufnr,
            desc = "Next Hunk",
        })

        -- Blame
        vim.keymap.set("n", "<leader>gb", function()
            gitsigns.blame_line({ full = true })
        end, {
            buffer = bufnr,
            desc = "Blame Line",
        })

        vim.keymap.set("n", "<leader>gB", gitsigns.blame, {
            buffer = bufnr,
            desc = "Blame Buffer",
        })

        -- Hunk operations
        vim.keymap.set("n", "<leader>gp", gitsigns.preview_hunk, {
            buffer = bufnr,
            desc = "Preview Hunk",
        })

        vim.keymap.set("n", "<leader>gs", gitsigns.stage_hunk, {
            buffer = bufnr,
            desc = "Stage Hunk",
        })

        vim.keymap.set("n", "<leader>gr", gitsigns.reset_hunk, {
            buffer = bufnr,
            desc = "Reset Hunk",
        })

        -- Text objects
        vim.keymap.set({ "o", "x" }, "ih", gitsigns.select_hunk, {
            buffer = bufnr,
            desc = "Inner Hunk",
        })

        -- UI
        vim.keymap.set("n", "<leader>ub", gitsigns.toggle_current_line_blame, {
            buffer = bufnr,
            desc = "Toggle Git Blame",
        })
    end,
})
