vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.diff', version = 'stable' },
})

local diff = require('mini.diff')
diff.setup({
  mappings = {
    apply = '<leader>ha',
    reset = '<leader>hr'
  }
})

vim.keymap.set('n', '<localleader>h', function()
    diff.toggle_overlay()
end, { desc = "Toggle hunk overlay" })
