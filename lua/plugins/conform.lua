require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
    },
    format_on_save = function(bufnr)
        local filename = vim.fs.basename(vim.api.nvim_buf_get_name(bufnr))

        if filename == "xmake.lua" then
            return nil
        end

        return {
            timeout_ms = 500,
            lsp_format = "fallback",
        }
    end,
})

vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
    require("conform").format({
        async = true,
        lsp_format = "fallback",
    })
end, { desc = "Format code" })
