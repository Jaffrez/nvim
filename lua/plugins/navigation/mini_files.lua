local files = require("mini.files")
local api = vim.api

local states = {}
local sort

local function get_state()
    local tab = api.nvim_get_current_tabpage()

    if not states[tab] then
        states[tab] = {
            show_dotfiles = false,
            show_gitignored = false,
            cache = {},
            ticks = {},
            pending = false,
            scheduled = false,
        }
    end

    return states[tab], tab
end

-- Refresh only when no directory buffer has pending edits.
local function refresh(state, tab)
    if
        states[tab] ~= state
        or api.nvim_get_current_tabpage() ~= tab
        or not state.pending
        or not files.get_explorer_state()
        or api.nvim_get_mode().mode ~= "n"
    then
        return
    end

    for buf, tick in pairs(state.ticks) do
        if api.nvim_buf_is_valid(buf) and api.nvim_buf_get_changedtick(buf) ~= tick then
            return
        end
    end

    state.pending = false

    files.refresh({
        content = {
            sort = sort,
        },
    })
end

-- Coalesce multiple refresh requests.
local function request_refresh(state, tab)
    state.pending = true

    if state.scheduled then
        return
    end

    state.scheduled = true

    vim.defer_fn(function()
        state.scheduled = false
        refresh(state, tab)
    end, 30)
end

-- Query Git asynchronously.
local function query_git(state, tab, dir, signature)
    local item = {
        signature = signature,
        ignored = {},
    }

    state.cache[dir] = item

    local ok, err = pcall(
        vim.system,
        {
            "git",
            "check-ignore",
            "--stdin",
            "-z",
        },
        {
            cwd = dir,
            stdin = signature .. "\0",
            text = false,
            timeout = 2000,
        },
        vim.schedule_wrap(function(result)
            if states[tab] ~= state or state.cache[dir] ~= item then
                return
            end

            if result.code ~= 0 then
                return
            end

            for name in (result.stdout or ""):gmatch("[^%z]+") do
                item.ignored[name] = true
            end

            if not state.show_gitignored and next(item.ignored) ~= nil then
                request_refresh(state, tab)
            end
        end)
    )

    if not ok then
        vim.notify("Mini.files: Failed to start Git: " .. tostring(err), vim.log.levels.WARN)
    end

    return item
end

-- Filter and sort directory entries.
sort = function(entries)
    if #entries == 0 then
        return entries
    end

    local state, tab = get_state()
    local ignored = {}

    if not state.show_gitignored then
        local dir = vim.fs.dirname(entries[1].path)

        local names = vim.tbl_map(function(entry)
            return entry.name
        end, entries)

        table.sort(names)

        local signature = table.concat(names, "\0")
        local item = state.cache[dir]

        if not item or item.signature ~= signature then
            item = query_git(state, tab, dir, signature)
        end

        ignored = item.ignored
    end

    entries = vim.tbl_filter(function(entry)
        local dotfile = vim.startswith(entry.name, ".")

        return (state.show_dotfiles or not dotfile) and not ignored[entry.name]
    end, entries)

    return files.default_sort(entries)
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
            local state, tab = get_state()

            state.show_dotfiles = not state.show_dotfiles
            request_refresh(state, tab)
        end, {
            buffer = buf,
            desc = "Toggle Dotfiles",
        })

        vim.keymap.set("n", "gI", function()
            local state, tab = get_state()

            state.show_gitignored = not state.show_gitignored
            request_refresh(state, tab)
        end, {
            buffer = buf,
            desc = "Toggle Gitignored Files",
        })

        vim.keymap.set("n", "gR", function()
            local state, tab = get_state()

            state.cache = {}
            request_refresh(state, tab)
        end, {
            buffer = buf,
            desc = "Refresh Gitignore Cache",
        })
    end,
})

-- Retry refresh when it is safe to do so.
api.nvim_create_autocmd({
    "CursorHold",
    "InsertLeave",
    "TabEnter",
}, {
    group = group,
    callback = function()
        local tab = api.nvim_get_current_tabpage()
        local state = states[tab]

        if state and state.pending then
            request_refresh(state, tab)
        end
    end,
})

-- Discard session cache when the explorer closes.
api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniFilesExplorerClose",
    callback = function()
        states[api.nvim_get_current_tabpage()] = nil
    end,
})

vim.keymap.set("n", "<leader>e", function()
    if files.close() == nil then
        local path = vim.api.nvim_buf_get_name(0)

        if vim.bo.buftype ~= "" or path == "" then
            path = vim.fn.getcwd()
        end

        files.open(path)
    end
end, { desc = "Toggle Explorer" })

vim.keymap.set("n", "<leader>E", function()
    files.open(vim.fn.getcwd(), false)
end, { desc = "Explore Working Directory" })
