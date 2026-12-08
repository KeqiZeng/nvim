vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.surround', version = 'stable' },
})

local ts_input = require('mini.surround').gen_spec.input.treesitter
require("mini.surround").setup({
  custom_surroundings = {
    f = {
      input = ts_input({ outer = '@function.outer', inner = '@function.inner' })
    },
  }
})
