local backdrop = require("utils.backdrop")
local neogit = require("neogit")

neogit.setup({
    kind = "floating",
    floating = {
        relative = "editor",
        width = 0.85,
        height = 0.8,
        style = "minimal",
        border = "none",
    },
})

local group = vim.api.nvim_create_augroup("NeogitBackdrop", {
    clear = true,
})

local function open_neogit()
    neogit.open({ kind = "floating" })

    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_win_get_buf(win)

    if vim.bo[buf].filetype ~= "NeogitStatus" then
        return
    end

    if vim.api.nvim_win_get_config(win).relative == "" then
        return
    end

    local backdrop_win = backdrop.open({
        blend = 60,
        zindex = 40,
    })

    vim.api.nvim_clear_autocmds({ group = group })

    vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        pattern = tostring(win),
        once = true,
        callback = function()
            vim.schedule(function()
                backdrop.close(backdrop_win)
            end)
        end,
    })
end

vim.keymap.set("n", "<leader>gg", open_neogit, {
    desc = "Git: Open Neogit",
})
