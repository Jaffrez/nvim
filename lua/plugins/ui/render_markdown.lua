require("render-markdown").setup({
    file_types = { "markdown" },
    render_modes = { "n", "c", "t" },
    overrides = {
        buftype = {
            nofile = {
                anti_conceal = {
                    enabled = false,
                },
                win_options = {
                    conceallevel = {
                        rendered = 3,
                    },
                    concealcursor = {
                        rendered = "nvic",
                    },
                },
            },
        },
    },
})
