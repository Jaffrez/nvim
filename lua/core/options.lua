vim.opt.number = true
vim.opt.numberwidth = 2

vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = -1
vim.opt.expandtab = true

vim.opt.mouse = ""

-- avoid increasing startup time
vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.fillchars:append({
    eob = " ",
})

vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.splitkeep = "screen"

vim.opt.laststatus = 3

vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

vim.opt.showmode = false

vim.opt.pumheight = 8

vim.opt.undofile = true

vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

vim.opt.termguicolors = true

vim.opt.signcolumn = "yes"

vim.opt.ruler = false

vim.opt.shadafile = "NONE"

vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.opt.shortmess:append("I")

vim.opt.linebreak = true
vim.opt.shiftround = true

vim.opt.modeline = false

vim.g.termfeatures = {
    osc52 = false,
}

-- for treesitter text objects
vim.g.no_plugin_maps = true

vim.cmd("syntax off")
