vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.notify', version = 'stable' },
})

local notify = require('mini.notify')
notify.setup()

vim.keymap.set('n', '<leader>nh', function()
    return notify.show_history()
end, { desc = "Show notification history" })

vim.keymap.set('n', '<leader>nc', function()
    return notify.clear()
end, { desc = "Clear all active notifications" })

vim.keymap.set('n', '<leader>nr', function()
    return notify.refresh()
end, { desc = "Refresh notification window" })
