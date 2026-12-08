vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.indentscope', version = 'stable' },
})

require('mini.indentscope').setup({
  symbol = "│"
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "help",
    "man",
    "gitcommit",
    "checkhealth",
    "lspinfo",
  },
  callback = function()
    vim.b.miniindentscope_disable = true
  end,
})
