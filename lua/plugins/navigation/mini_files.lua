local files = require("mini.files")
local api = vim.api

local states = {}
local git_available = vim.fn.executable("git") == 1
local git_timeout = 500

-- Get the explorer state for the current tabpage.
local function get_state()
    local tab = api.nvim_get_current_tabpage()

    if not states[tab] then
        states[tab] = {
            show_dotfiles = false,
            show_gitignored = false,
            cache = {},
            ticks = {},
        }
    end

    return states[tab]
end

-- Generate a Git-compatible relative path.
local function git_path(entry)
    local path = "./" .. entry.name

    if entry.fs_type == "directory" then
        path = path .. "/"
    end

    return path
end

-- Query Git synchronously and cache the result.
local function get_ignored(state, entries)
    if not git_available or #entries == 0 then
        return {}
    end

    local dir = vim.fs.dirname(entries[1].path)

    if not vim.fs.root(dir, ".git") then
        return {}
    end

    local paths = vim.tbl_map(git_path, entries)

    table.sort(paths)

    local signature = table.concat(paths, "\0")
    local cached = state.cache[dir]

    if cached and cached.signature == signature then
        return cached.ignored
    end

    local ok, result = pcall(function()
        return vim.system({
            "git",
            "check-ignore",
            "--stdin",
            "-z",
        }, {
            cwd = dir,
            stdin = signature .. "\0",
            text = false,
        }):wait(git_timeout)
    end)

    -- Exit code 0: some paths are ignored.
    -- Exit code 1: no paths are ignored.
    -- Other exit codes indicate an error.
    if not ok or (result.code ~= 0 and result.code ~= 1) then
        return {}
    end

    local ignored = {}

    for path in (result.stdout or ""):gmatch("[^%z]+") do
        ignored[path] = true
    end

    state.cache[dir] = {
        signature = signature,
        ignored = ignored,
    }

    return ignored
end

-- Filter directory entries before rendering.
local function sort(entries)
    if #entries == 0 then
        return entries
    end

    local state = get_state()
    local ignored = {}

    if not state.show_gitignored then
        ignored = get_ignored(state, entries)
    end

    local filtered = vim.tbl_filter(function(entry)
        local dotfile = vim.startswith(entry.name, ".")

        return (state.show_dotfiles or not dotfile) and not ignored[git_path(entry)]
    end, entries)

    return files.default_sort(filtered)
end

-- Check for pending directory buffer edits.
local function can_refresh(state)
    if not files.get_explorer_state() then
        return false
    end

    for buf, tick in pairs(state.ticks) do
        if not api.nvim_buf_is_valid(buf) then
            state.ticks[buf] = nil
        elseif api.nvim_buf_get_changedtick(buf) ~= tick then
            vim.notify("Mini.files: Synchronize pending changes first", vim.log.levels.WARN)

            return false
        end
    end

    return true
end

-- Update the explorer immediately.
local function refresh()
    files.refresh({
        content = {
            sort = sort,
        },
    })
end

files.setup({
    content = {
        sort = sort,
    },

    mappings = {
        go_in = "L",
        go_in_plus = "l",
    },

    options = {
        permanent_delete = false,
        use_as_default_explorer = true,
    },

    windows = {
        max_number = 3,
        preview = true,
        width_focus = 35,
        width_nofocus = 20,
        width_preview = 50,
    },
})

local group = api.nvim_create_augroup("MiniFilesConfig", {
    clear = true,
})

-- Track the last unmodified state of directory buffers.
api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniFilesBufferUpdate",
    callback = function(args)
        local state = get_state()
        local buf = args.data.buf_id
        local name = api.nvim_buf_get_name(buf)
        local path = name:match("^minifiles://%d+/(.*)$")

        if not path or vim.fn.isdirectory(path) ~= 1 then
            state.ticks[buf] = nil
            return
        end

        state.ticks[buf] = api.nvim_buf_get_changedtick(buf)
    end,
})

-- Buffer-local mappings.
api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniFilesBufferCreate",
    callback = function(args)
        local buf = args.data.buf_id

        vim.keymap.set("n", "g.", function()
            local state = get_state()

            if not can_refresh(state) then
                return
            end

            state.show_dotfiles = not state.show_dotfiles

            refresh()
        end, {
            buffer = buf,
            desc = "Toggle Dotfiles",
        })

        vim.keymap.set("n", "gI", function()
            local state = get_state()

            if not can_refresh(state) then
                return
            end

            state.show_gitignored = not state.show_gitignored

            refresh()
        end, {
            buffer = buf,
            desc = "Toggle Gitignored Files",
        })

        vim.keymap.set("n", "gR", function()
            local state = get_state()

            if not can_refresh(state) then
                return
            end

            state.cache = {}

            refresh()
        end, {
            buffer = buf,
            desc = "Refresh Gitignore Cache",
        })
    end,
})

-- Discard session state when the explorer closes.
api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniFilesExplorerClose",
    callback = function()
        states[api.nvim_get_current_tabpage()] = nil
    end,
})

-- Remove states belonging to closed tabpages.
api.nvim_create_autocmd("TabClosed", {
    group = group,
    callback = function()
        for tab in pairs(states) do
            if not api.nvim_tabpage_is_valid(tab) then
                states[tab] = nil
            end
        end
    end,
})

-- Toggle the explorer.
vim.keymap.set("n", "<leader>e", function()
    if files.close() == nil then
        local path = api.nvim_buf_get_name(0)

        if vim.bo.buftype ~= "" or path == "" then
            path = vim.fn.getcwd()
        end

        files.open(path)
    end
end, {
    desc = "Toggle Explorer",
})

-- Explore the current working directory.
vim.keymap.set("n", "<leader>E", function()
    files.open(vim.fn.getcwd(), false)
end, {
    desc = "Explore Working Directory",
})
