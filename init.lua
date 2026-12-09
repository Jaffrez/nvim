if vim.fn.has("nvim-0.12") ~= 1 then
    vim.notify("Please upgrade your neovim(require v0.12+)", vim.log.levels.WARN)
    vim.cmd("cquit")
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.loader.enable()

require("vim._core.ui2").enable({})

local utils = require("utils")

utils.disable_plugins()

require("core.options")
require("core.keymaps")
require("core.autocmds")

if vim.g.neovide then
    require("core.neovide")
end

require("plugins")
