local colors = require("catppuccin.palettes").get_palette("macchiato")
local icons = require("mini.icons")

local function escape(text)
    return (text:gsub("%%", "%%%%"))
end

local redraw_status = vim.schedule_wrap(function()
    vim.cmd.redrawstatus()
end)

-- Mode

local mode_names = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    V = "VISUAL",
    ["\22"] = "VISUAL",
    s = "SELECT",
    S = "SELECT",
    ["\19"] = "SELECT",
    R = "REPLACE",
    c = "COMMAND",
    t = "TERMINAL",
    r = "NORMAL",
    ["!"] = "COMMAND",
}

local mode_colors = {
    NORMAL = colors.blue,
    INSERT = colors.green,
    VISUAL = colors.mauve,
    SELECT = colors.mauve,
    REPLACE = colors.red,
    COMMAND = colors.peach,
    TERMINAL = colors.green,
}

local mode = {
    init = function(self)
        self.label = mode_names[vim.api.nvim_get_mode().mode:sub(1, 1)] or "UNKNOWN"
        self.color = mode_colors[self.label] or colors.overlay1
    end,
    {
        provider = function(self)
            return "  %-8(" .. self.label .. "%)"
        end,
        hl = function(self)
            return {
                fg = colors.base,
                bg = self.color,
                bold = true,
            }
        end,
    },
    {
        provider = "",
        hl = function(self)
            return { fg = self.color }
        end,
    },
}

-- Cursor position

local position = {
    provider = " %-10(%P %l:%c%)",
    hl = { fg = colors.overlay1 },
}

-- File information

local file = {
    init = function(self)
        local path = vim.api.nvim_buf_get_name(0)
        local buftype = vim.bo.buftype
        local filetype = vim.bo.filetype

        if buftype == "terminal" then
            self.icon = ""
            self.name = "Terminal"
        elseif path == "" then
            self.icon = icons.get("filetype", filetype)
            self.name = "[No Name]"
        else
            self.icon = icons.get("file", path)
            self.name = vim.fs.basename(path)
        end
    end,
    {
        provider = "",
        hl = { fg = colors.red },
    },
    {
        provider = function(self)
            return escape(self.icon .. " " .. self.name .. " ")
        end,
        hl = {
            fg = colors.base,
            bg = colors.red,
        },
    },
    {
        condition = function()
            return vim.bo.modified
        end,
        provider = "[+] ",
        hl = {
            fg = colors.base,
            bg = colors.red,
        },
    },
}

-- Directory

local directory = {
    {
        provider = "",
        hl = {
            fg = colors.flamingo,
            bg = colors.red,
        },
    },
    {
        provider = function()
            local path = vim.api.nvim_buf_get_name(0)
            local dir

            if vim.bo.buftype == "" and path ~= "" then
                dir = vim.fs.dirname(path)
            else
                dir = vim.fn.getcwd()
            end

            dir = dir or vim.fn.getcwd()

            local name = vim.fs.basename(dir)

            if name == "" then
                name = dir
            end

            return "  " .. escape(name) .. " "
        end,
        hl = {
            fg = colors.base,
            bg = colors.flamingo,
        },
    },
}

-- LSP clients

local lsp = {
    init = function(self)
        local names, seen = {}, {}

        for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
            if not seen[client.name] then
                names[#names + 1] = client.name
                seen[client.name] = true
            end
        end

        table.sort(names)
        self.names = table.concat(names, ", ")
    end,
    {
        condition = function(self)
            return self.names ~= ""
        end,
        {
            provider = " ",
            hl = { fg = colors.green },
        },
        {
            provider = function(self)
                return escape(self.names) .. " "
            end,
            hl = { fg = colors.text },
        },
    },
}

vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
    group = vim.api.nvim_create_augroup("HeirlineLsp", {
        clear = true,
    }),
    callback = redraw_status,
})

-- Diagnostics

local severity = vim.diagnostic.severity

local function diagnostic_item(level, icon, highlight)
    return {
        condition = function(self)
            return (self.counts[level] or 0) > 0
        end,
        provider = function(self)
            return icon .. " " .. self.counts[level] .. " "
        end,
        hl = highlight,
    }
end

local diagnostics = {
    init = function(self)
        self.counts = vim.diagnostic.count(0)
    end,
    diagnostic_item(severity.ERROR, "", "DiagnosticError"),
    diagnostic_item(severity.WARN, "", "DiagnosticWarn"),
    diagnostic_item(severity.INFO, "", "DiagnosticInfo"),
    diagnostic_item(severity.HINT, "󰌵", "DiagnosticHint"),
    update = {
        "DiagnosticChanged",
        "BufEnter",
        "WinEnter",
        callback = redraw_status,
    },
}

local git = {
    init = function(self)
        self.head = vim.b.gitsigns_head

        if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
            self.head = vim.g.gitsigns_head
        end
    end,
    {
        condition = function(self)
            return self.head ~= nil and self.head ~= ""
        end,
        provider = function(self)
            return "  " .. escape(self.head) .. " "
        end,
        hl = { fg = colors.mauve },
    },
}

vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("HeirlineGit", {
        clear = true,
    }),
    pattern = "GitSignsUpdate",
    callback = redraw_status,
})

-- Alignment

local align = {
    provider = "%=",
}

-- Setup

require("heirline").setup({
    statusline = {
        hl = { bg = colors.surface0 },
        mode,
        position,
        git,
        align,
        diagnostics,
        align,
        lsp,
        file,
        directory,
    },
})

vim.api.nvim_create_autocmd({
    "ModeChanged",
    "BufEnter",
    "WinEnter",
    "TermLeave",
    "TermClose",
}, {
    group = vim.api.nvim_create_augroup("HeirlineMode", { clear = true }),
    callback = redraw_status,
})
