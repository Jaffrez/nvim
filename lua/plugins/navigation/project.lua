require("project").setup({
    use_git = false,

    lsp = {
        enabled = false,
    },

    manual_mode = false,
    scope_chdir = "global",
    enable_autochdir = false,

    patterns = {
        ".git",
        ".nvim.lua",
        "Cargo.toml",
        "xmake.lua",
        "CMakeLists.txt",
        "Makefile",
        "pyproject.toml",
        "package.json",
        "*.uvproj",
        "*.uvprojx",
        "*.sln",
        "*.csproj",
    },

    fzf_lua = {
        enabled = true,
    },
})

vim.keymap.set("n", "<leader>fp", "<cmd>Project fzf-lua<cr>", {
    desc = "Project: Find Projects",
})
