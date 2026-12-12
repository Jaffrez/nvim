vim.lsp.config("*", {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
})

local arm_gcc = vim.fn.exepath("arm-none-eabi-gcc")
local clangd_cmd = { "clangd", "--background-index" }
if arm_gcc ~= "" then
    table.insert(clangd_cmd, "--query-driver=" .. arm_gcc:gsub("\\", "/"))
end
vim.lsp.config("clangd", { cmd = clangd_cmd })

local xmake_library = "D:/xmake_luals/library"

vim.lsp.config("lua_ls", {
    on_init = function(client)
        local root = client.root_dir
        if not root or not vim.uv.fs_stat(vim.fs.joinpath(root, "xmake.lua")) then
            return
        end

        local settings = vim.deepcopy(client.settings)
        settings.Lua = settings.Lua or {}
        settings.Lua.workspace = settings.Lua.workspace or {}
        local ws = settings.Lua.workspace
        ws.library = ws.library or {}
        if not vim.tbl_contains(ws.library, xmake_library) then
            table.insert(ws.library, xmake_library)
        end

        client.settings = settings
        client:notify("workspace/didChangeConfiguration", { settings = settings })
    end,
})

vim.lsp.config("rust_analyzer", {
    settings = {
        ["rust-analyzer"] = {
            cargo = {
                autoreload = true,
            },
            files = {
                watcher = "server",
            },
        },
    },
})

vim.lsp.enable({
    "lua_ls",
    "clangd",
    "rust_analyzer",
    "basedpyright",
    "ruff",
    "just",
    "tombi",
})

vim.diagnostic.config({
    virtual_text = false,
    virtual_lines = false,
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),

    callback = function(args)
        local fzf = require("fzf-lua")
        local bufnr = args.buf

        -- Navigation
        vim.keymap.set("n", "gd", fzf.lsp_definitions, {
            buffer = bufnr,
            desc = "Go to Definition",
        })

        vim.keymap.set("n", "gD", fzf.lsp_declarations, {
            buffer = bufnr,
            desc = "Go to Declaration",
        })

        vim.keymap.set("n", "grr", fzf.lsp_references, {
            buffer = bufnr,
            desc = "Find References",
        })

        vim.keymap.set("n", "gri", fzf.lsp_implementations, {
            buffer = bufnr,
            desc = "Go to Implementation",
        })

        vim.keymap.set("n", "grt", fzf.lsp_typedefs, {
            buffer = bufnr,
            desc = "Go to Type Definition",
        })

        -- Code
        vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, {
            buffer = bufnr,
            desc = "Code Action",
        })

        vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, {
            buffer = bufnr,
            desc = "Rename Symbol",
        })

        -- UI
        vim.keymap.set("n", "<leader>ui", function()
            local filter = { bufnr = bufnr }

            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
        end, {
            buffer = bufnr,
            desc = "Toggle Inlay Hints",
        })
    end,
})
