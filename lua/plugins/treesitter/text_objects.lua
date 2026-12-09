require("nvim-treesitter-textobjects").setup({
    select = {
        lookahead = true,
    },

    move = {
        set_jumps = true,
    },
})

local move = require("nvim-treesitter-textobjects.move")
local select = require("nvim-treesitter-textobjects.select")

-- Text objects
vim.keymap.set({ "x", "o" }, "if", function()
    select.select_textobject("@function.inner", "textobjects")
end, { desc = "Inner Function" })

vim.keymap.set({ "x", "o" }, "af", function()
    select.select_textobject("@function.outer", "textobjects")
end, { desc = "Around Function" })

vim.keymap.set({ "x", "o" }, "ia", function()
    select.select_textobject("@parameter.inner", "textobjects")
end, { desc = "Inner Parameter" })

vim.keymap.set({ "x", "o" }, "aa", function()
    select.select_textobject("@parameter.outer", "textobjects")
end, { desc = "Around Parameter" })

vim.keymap.set({ "x", "o" }, "ic", function()
    select.select_textobject("@class.inner", "textobjects")
end, { desc = "Inner Class" })

vim.keymap.set({ "x", "o" }, "ac", function()
    select.select_textobject("@class.outer", "textobjects")
end, { desc = "Around Class" })

vim.keymap.set({ "x", "o" }, "il", function()
    select.select_textobject("@loop.inner", "textobjects")
end, { desc = "Inner Loop" })

vim.keymap.set({ "x", "o" }, "al", function()
    select.select_textobject("@loop.outer", "textobjects")
end, { desc = "Around Loop" })

vim.keymap.set({ "x", "o" }, "ii", function()
    select.select_textobject("@conditional.inner", "textobjects")
end, { desc = "Inner Conditional" })

vim.keymap.set({ "x", "o" }, "ai", function()
    select.select_textobject("@conditional.outer", "textobjects")
end, { desc = "Around Conditional" })

-- Navigation
vim.keymap.set({ "n", "x", "o" }, "[f", function()
    move.goto_previous_start("@function.outer", "textobjects")
end, { desc = "Previous Function Start" })

vim.keymap.set({ "n", "x", "o" }, "]f", function()
    move.goto_next_start("@function.outer", "textobjects")
end, { desc = "Next Function Start" })

vim.keymap.set({ "n", "x", "o" }, "[F", function()
    move.goto_previous_end("@function.outer", "textobjects")
end, { desc = "Previous Function End" })

vim.keymap.set({ "n", "x", "o" }, "]F", function()
    move.goto_next_end("@function.outer", "textobjects")
end, { desc = "Next Function End" })
