require("arborist").setup({
    update_cadence = "weekly",
    prefer_wasm = false,
    compiler = { "zig", "cc", "-s" },
    install_popular = false,
    ensure_installed = {
        "c",
        "cpp",
        "html",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "rust",
        "toml",
        "yaml",
        "latex",
    },
})
