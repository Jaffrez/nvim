vim.o.guifont = "Maple Mono NF CN,Noto Color Emoji:h13"
vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_progress_bar_enabled = false
vim.g.neovide_input_ime = false

local function set_ime(args)
    vim.g.neovide_input_ime = args.event:match("Enter$") ~= nil
end

local ime_input = vim.api.nvim_create_augroup("ime_input", {
    clear = true,
})

vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
    group = ime_input,
    callback = set_ime,
})

vim.api.nvim_create_autocmd({ "CmdlineEnter", "CmdlineLeave" }, {
    group = ime_input,
    pattern = { "/", "?" },
    callback = set_ime,
})
