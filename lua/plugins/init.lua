vim.pack.add({
    -- lib
    { src = "https://github.com/saghen/blink.lib", name = "blink_lib" },
    -- ui
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    { src = "https://github.com/nvim-mini/mini.icons", name = "mini_icons" },
    { src = "https://github.com/rebelot/heirline.nvim", name = "heirline" },
    { src = "https://github.com/j-hui/fidget.nvim", name = "fidget" },
    { src = "https://github.com/rachartier/tiny-inline-diagnostic.nvim", name = "tiny_inline_diagnostic" },
    { src = "https://github.com/akinsho/toggleterm.nvim", name = "toggleterm" },
    { src = "https://github.com/meanderingprogrammer/render-markdown.nvim", name = "render_markdown" },
    { src = "https://github.com/folke/which-key.nvim", name = "which_key" },
    { src = "https://github.com/Bekaboo/dropbar.nvim", name = "dropbar" },
    -- treesitter
    { src = "https://github.com/arborist-ts/arborist.nvim", name = "arborist" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context", name = "treesitter_context" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", name = "treesitter_textobjects" },
    -- editing
    { src = "https://github.com/saghen/blink.cmp", name = "blink_cmp" },
    { src = "https://github.com/nvim-mini/mini.surround", name = "mini_surround" },
    { src = "https://github.com/saghen/blink.pairs", name = "blink_pairs" },
    -- language
    { src = "https://github.com/mason-org/mason.nvim", name = "mason" },
    { src = "https://github.com/neovim/nvim-lspconfig", name = "lspconfig" },
    { src = "https://github.com/folke/lazydev.nvim", name = "lazydev" },
    { src = "https://github.com/stevearc/conform.nvim", name = "conform" },
    -- navigation
    { src = "https://github.com/ibhagwan/fzf-lua", name = "fzf_lua" },
    { src = "https://github.com/DrKJeff16/project.nvim", name = "project" },
    { src = "https://github.com/nvim-mini/mini.files", name = "mini_files" },
    -- git
    { src = "https://github.com/lewis6991/gitsigns.nvim", name = "gitsigns" },
    { src = "https://github.com/neogitorg/neogit", name = "neogit" },
})

require("plugins.ui.catppuccin")
require("plugins.ui.mini_icons")
require("plugins.ui.heirline")

require("plugins.treesitter.arborist")
require("plugins.treesitter.context")
require("plugins.treesitter.text_objects")

require("plugins.language.mason")
require("plugins.language.lsp")
require("plugins.language.lazydev")
require("plugins.language.conform")

require("plugins.editing.blink_cmp")
require("plugins.editing.mini_surround")
require("plugins.editing.blink_pairs")

require("plugins.navigation.fzf_lua")
require("plugins.navigation.project")
require("plugins.navigation.mini_files")

require("plugins.git.gitsigns")
require("plugins.git.neogit")

require("plugins.ui.fidget")
require("plugins.ui.tiny_inline_diagnostic")
require("plugins.ui.toggleterm")
require("plugins.ui.render_markdown")
require("plugins.ui.which_key")
require("plugins.ui.dropbar")
