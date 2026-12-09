local M = {}

function M.init()
    -- archive handlers
    vim.g.loaded_gzip = 1
    vim.g.loaded_tarPlugin = 1
    vim.g.loaded_zipPlugin = 1

    -- built-in plugins
    vim.g.loaded_netrw = 1
    vim.g.loaded_remote_plugins = 1
    vim.g.loaded_shada_plugin = 1
    vim.g.loaded_spellfile_plugin = 1
    vim.g.loaded_man = 1
    vim.g.editorconfig = false
    vim.g.loaded_tutor_mode_plugin = 1
    vim.g.loaded_matchit = 1
    vim.g.loaded_matchparen = 1
    vim.g.loaded_nvim_net_plugin = 1

    -- external language providers
    vim.g.loaded_python3_provider = 0
    vim.g.loaded_ruby_provider = 0
    vim.g.loaded_perl_provider = 0
    vim.g.loaded_node_provider = 0
end

return M
