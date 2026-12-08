local term_buf = nil
local term_height = 20
local augroup_name = "LocalTerminal"

local function set_buf_option(buf, name, value)
    vim.api.nvim_set_option_value(name, value, { buf = buf })
end

local function set_win_option(win, name, value)
    vim.api.nvim_set_option_value(name, value, { win = win })
end

local function is_running_terminal(buf)
    if buf == nil or not vim.api.nvim_buf_is_valid(buf) then
        return false
    end

    local channel = vim.bo[buf].channel
    return channel > 0 and vim.fn.jobwait({ channel }, 0)[1] == -1
end

local function open_split()
    vim.cmd(("belowright %dsplit"):format(term_height))
    return vim.api.nvim_get_current_win()
end

local function hide_terminal_window(win)
    if #vim.api.nvim_list_wins() > 1 then
        vim.api.nvim_win_close(win, false)
        return
    end

    vim.api.nvim_set_current_win(win)
    vim.cmd("enew")
end

local function apply_terminal_options(buf, win)
    -- Buffer options
    set_buf_option(buf, "buflisted", false)
    set_buf_option(buf, "bufhidden", "hide")

    -- Window options
    set_win_option(win, "number", false)
    set_win_option(win, "relativenumber", false)
    set_win_option(win, "cursorline", false)
    set_win_option(win, "list", false)
    set_win_option(win, "spell", false)
    set_win_option(win, "wrap", false)
    set_win_option(win, "signcolumn", "no")
    set_win_option(win, "cursorcolumn", false)
    set_win_option(win, "foldenable", false)

    vim.b[buf].miniindentscope_disable = true
end

local function toggle()
    if not is_running_terminal(term_buf) then
        local win = open_split()
        vim.cmd("terminal")
        term_buf = vim.api.nvim_get_current_buf()
        apply_terminal_options(term_buf, win)
        vim.cmd("startinsert")
    else
        local term_open = nil
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == term_buf then
                term_open = win
                break
            end
        end

        if term_open ~= nil then
            hide_terminal_window(term_open)
        else
            local win = open_split()
            vim.api.nvim_win_set_buf(win, term_buf)
            apply_terminal_options(term_buf, win)
            vim.cmd("startinsert")
        end
    end
end

local function setup()
    local augroup = vim.api.nvim_create_augroup(augroup_name, { clear = true })

    -- Terminal mode keymaps
    vim.keymap.set("t", "<C-w>k", "<C-\\><C-n><C-w>k", { desc = "Move to window above", noremap = true, silent = true })
    vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode", noremap = true, silent = true })
    vim.keymap.set({ "n", "t" }, "<C-t>", toggle, { desc = "Toggle terminal", noremap = true, silent = true })

    vim.api.nvim_create_autocmd("TermOpen", {
        group = augroup,
        pattern = "*",
        callback = function(event)
            apply_terminal_options(event.buf, vim.api.nvim_get_current_win())
        end
    })

    vim.api.nvim_create_autocmd("BufEnter", {
        group = augroup,
        pattern = "term://*",
        callback = function()
            vim.cmd("startinsert")
        end
    })
end

setup()
