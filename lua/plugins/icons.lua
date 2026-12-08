vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.icons', version = 'stable' },
})

local icons = require('mini.icons')
icons.setup()
icons.mock_nvim_web_devicons()
