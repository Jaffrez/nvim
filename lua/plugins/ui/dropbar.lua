local dropbar = require("dropbar")
local sources = require("dropbar.sources")
local utils = require("dropbar.utils")

local config = {
    bar = {
        sources = function(buf, _)
            if vim.bo[buf].ft == "markdown" then
                return { sources.markdown }
            end

            return {
                utils.source.fallback({
                    sources.lsp,
                    sources.treesitter,
                }),
            }
        end,
    },
}

if vim.g.neovide then
    local configs = require("dropbar.configs")
    local bar_type = require("dropbar.bar").dropbar_t
    local menu_type = require("dropbar.menu").dropbar_menu_t

    local enabled = configs.opts.bar.enable
    local redraw = bar_type.redraw
    local eval_win_configs = menu_type.eval_win_configs
    local active_bar

    config.bar.enable = false
    config.bar.hover = false

    -- Redraw the tabline when the breadcrumb changes.
    bar_type.redraw = function(self)
        local previous = self.string_cache

        redraw(self)

        if self == active_bar and previous ~= self.string_cache then
            vim.cmd.redrawtabline()
        end
    end

    -- Position the root menu below the tabline.
    menu_type.eval_win_configs = function(self)
        eval_win_configs(self)

        if self.prev_menu then
            return
        end

        if not self.prev_win or not vim.api.nvim_win_is_valid(self.prev_win) then
            return
        end

        local offset = vim.api.nvim_win_get_position(self.prev_win)[2]

        local opts = self._win_configs

        if type(self.win_configs.col) == "number" then
            opts.col = self.win_configs.col + offset
        else
            local mouse = vim.fn.getmousepos()
            local bar = utils.bar.get({
                win = self.prev_win,
            })

            local col = math.max(0, mouse.screencol - 1 - offset)

            local range

            if bar then
                local _, symbol_range = bar:get_component_at(col)
                range = symbol_range
            end

            opts.col = offset + (range and range.start or col)
        end

        opts.relative = "editor"
        opts.win = nil
        opts.row = 1
    end

    local function is_valid(bar)
        return bar
            and vim.api.nvim_win_is_valid(bar.win)
            and vim.api.nvim_win_get_buf(bar.win) == bar.buf
            and vim.api.nvim_win_get_tabpage(bar.win) == vim.api.nvim_get_current_tabpage()
    end

    -- Render the cached breadcrumb in the global tabline.
    _G.DropbarTabline = function()
        if not is_valid(active_bar) then
            return ""
        end

        local offset = vim.api.nvim_win_get_position(active_bar.win)[2]

        return "%#WinBar#" .. string.rep(" ", offset) .. active_bar.string_cache
    end

    local function refresh()
        local win = vim.api.nvim_get_current_win()
        local buf = vim.api.nvim_win_get_buf(win)
        local buftype = vim.bo[buf].buftype

        -- Preserve breadcrumbs in floating and terminal windows.
        if vim.api.nvim_win_get_config(win).relative ~= "" or buftype == "terminal" then
            return
        end

        active_bar = nil

        if buftype == "" and enabled(buf, win) then
            active_bar = _G.dropbar.bars[buf][win]
            active_bar:update()
        end

        vim.cmd.redrawtabline()
    end

    local function set_highlights()
        vim.api.nvim_set_hl(0, "TabLine", {
            link = "WinBar",
        })

        vim.api.nvim_set_hl(0, "TabLineFill", {
            link = "WinBar",
        })
    end

    dropbar.setup(config)

    local group = vim.api.nvim_create_augroup("DropbarTabline", { clear = true })

    vim.api.nvim_create_autocmd({
        "BufEnter",
        "WinEnter",
        "FileType",
        "LspAttach",
        "LspDetach",
        "WinResized",
        "WinClosed",
        "TabEnter",
    }, {
        group = group,
        callback = vim.schedule_wrap(refresh),
    })

    vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = set_highlights,
    })

    set_highlights()

    vim.o.showtabline = 2
    vim.o.tabline = "%{%v:lua.DropbarTabline()%}"

    vim.schedule(refresh)
else
    dropbar.setup(config)
end

vim.keymap.set("n", "<leader>cb", require("dropbar.api").pick, {
    desc = "Code: Pick breadcrumb",
})
