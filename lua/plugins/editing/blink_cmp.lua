local cmp = require("blink.cmp")

local opts = {
    fuzzy = {
        implementation = "rust",
    },
    keymap = {
        preset = "super-tab",
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-k>"] = { "select_prev", "fallback" },
    },
    completion = {
        menu = {
            draw = {
                columns = {
                    { "kind_icon" },
                    { "label", gap = 1 },
                    { "kind" },
                },
                components = {
                    kind_icon = {
                        highlight = function(ctx)
                            return "BlinkCmpKind" .. ctx.kind
                        end,
                    },
                    kind = {
                        highlight = function(ctx)
                            return "BlinkCmpKind" .. ctx.kind
                        end,
                    },
                },
            },
        },
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 500,
        },
    },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        per_filetype = {
            lua = { inherit_defaults = true, "lazydev" },
        },
        providers = {
            lazydev = {
                name = "LazyDev",
                module = "lazydev.integrations.blink",
                score_offset = 100,
            },
        },
    },
}

if cmp.library_available() then
    cmp.setup(opts)
else
    cmp.build()
        :on_resolve(vim.schedule_wrap(function()
            cmp.setup(opts)
        end))
        :on_reject(vim.schedule_wrap(function(err)
            vim.notify("Failed to build blink.cmp: " .. tostring(err), vim.log.levels.ERROR)
        end))
end
