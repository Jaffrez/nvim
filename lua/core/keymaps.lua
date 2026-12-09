vim.keymap.set("i", "jj", "<ESC>", { desc = "Exit insert mode" })
vim.keymap.set("n", "<ESC>", "<cmd>noh<cr>", { desc = "Remove highlight" })

vim.keymap.set("x", ">", ">gv", { desc = "Indent selection right" })
vim.keymap.set("x", "<", "<gv", { desc = "Indent selection left" })

vim.keymap.set("t", "<C-k><C-k>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

vim.keymap.set("n", "<leader>mu", function()
    vim.pack.update()
end, { desc = "Update Plugins" })

vim.keymap.set("n", "<leader>ml", function()
    vim.pack.update(nil, { offline = true })
end, { desc = "List Plugins" })
