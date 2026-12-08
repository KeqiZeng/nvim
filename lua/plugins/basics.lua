vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.basics', version = 'stable' },
})

require('mini.basics').setup({
  autocommands = {
    relnum_in_visual_mode = true,
  }
})
