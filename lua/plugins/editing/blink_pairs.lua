local pairs = require("blink.pairs")

local opts = {
    highlights = {
        groups = {},
    },
}

if pairs.library_available() then
    pairs.setup(opts)
else
    pairs.build()
        :on_resolve(vim.schedule_wrap(function()
            pairs.setup(opts)
        end))
        :on_reject(vim.schedule_wrap(function(err)
            vim.notify(
                "Failed to build blink.pairs: " .. tostring(err),
                vim.log.levels.ERROR
            )
        end))
end
