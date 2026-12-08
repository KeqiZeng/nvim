local autocmd = vim.api.nvim_create_autocmd

local function augroup(name)
    return vim.api.nvim_create_augroup(name, { clear = true })
end

autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    group = augroup("checktime"),
    callback = function()
        if vim.opt.buftype ~= "nofile" then
            vim.cmd("checktime")
        end
    end,
    desc = "Check for file changes",
})

-- Auto switch input method when leaving insert mode
local switch_cmd = "im-select"
local function setup_im_autoswitch()
    local default_im = "com.apple.keylayout.ABC"

    autocmd("InsertLeave", {
        group = augroup("im_autoswitch"),
        callback = function()
            -- Get current input method and switch if needed
            vim.fn.jobstart(switch_cmd, {
                stdout_buffered = true,
                on_stdout = function(_, data)
                    if data and data[1] and data[1] ~= default_im then
                        vim.fn.jobstart(switch_cmd .. " " .. default_im)
                    end
                end,
            })
        end,
        desc = "Auto switch to default input method when leaving insert mode"
    })
end

-- Initialize input method autoswitch if switch_cmd is available
if vim.fn.executable(switch_cmd) == 1 then
    setup_im_autoswitch()
else
    vim.notify(switch_cmd .. " not found. Input method autoswitch disabled.", vim.log.levels.WARN)
end
