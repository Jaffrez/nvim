if vim.g.neovide then
    -- Disable IME by default
    vim.g.neovide_input_ime = false

    local function set_ime(args)
        vim.g.neovide_input_ime = args.event:match("Enter$") ~= nil
    end

    local group = vim.api.nvim_create_augroup("ime_input", {
        clear = true,
    })

    vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
        group = group,
        callback = set_ime,
    })

    vim.api.nvim_create_autocmd({ "CmdlineEnter", "CmdlineLeave" }, {
        group = group,
        pattern = "[/\\?]",
        callback = set_ime,
    })
end

-- keep markdown syntax concealed when navigating LSP hover windows
vim.api.nvim_create_autocmd("WinEnter", {
    group = vim.api.nvim_create_augroup("HoverConceal", { clear = true }),
    callback = function()
        local win = vim.api.nvim_get_current_win()

        vim.schedule(function()
            if not vim.api.nvim_win_is_valid(win) then
                return
            end

            local buf = vim.api.nvim_win_get_buf(win)

            if
                vim.api.nvim_win_get_config(win).relative ~= ""
                and vim.bo[buf].filetype == "markdown"
                and vim.bo[buf].buftype == "nofile"
            then
                vim.wo[win].conceallevel = 3
                vim.wo[win].concealcursor = "nvic"
            end
        end)
    end,
})
