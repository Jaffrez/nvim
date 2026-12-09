local which_key = require("which-key")

which_key.setup({
    plugins = {
        spelling = {
            enabled = false,
        },
    },
})

which_key.add({
    { "<leader>f", group = "Find" },
    { "<leader>c", group = "Code" },
    { "<leader>g", group = "Git" },
    { "<leader>m", group = "Manage" },
    { "<leader>u", group = "UI" },
})
