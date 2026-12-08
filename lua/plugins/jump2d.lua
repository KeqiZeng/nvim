vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.jump2d', version = 'stable' },
})

local jump2d = require('mini.jump2d')
local word = jump2d.gen_spotter.union(
    jump2d.gen_spotter.pattern('^()[%a]', 'none'),   -- match word at line start
    jump2d.gen_spotter.pattern('%s()[%a]', 'none'),  -- match word after space
    jump2d.gen_spotter.pattern('[%p]()[%a]', 'none') -- match word after punctuation
)
local number = jump2d.gen_spotter.union(
    jump2d.gen_spotter.pattern('^()[%d]', 'none'),              -- match number at line start
    jump2d.gen_spotter.pattern('[^%d%a%.]%f[%d]()[%d]', 'none') -- match start of number, not after letter/dot/digit
)
local multi_punct = jump2d.gen_spotter.pattern('()[%p][%p][%p]*', 'none')
local camel_case = jump2d.gen_spotter.pattern('[%l][%u]', 'end')

jump2d.setup({
  spotter = jump2d.gen_spotter.union(
    word,
    number,
    multi_punct,
    camel_case
  ),
  view = {
      dim = true,
      n_steps_ahead = 2,
  },
  mappings = {
      start_jumping = 'gs',
  },
})

vim.keymap.set(
    { 'n', 'x', 'o' }, '\\\\',
    '<Cmd>lua MiniJump2d.start(MiniJump2d.builtin_opts.line_start)<CR>',
    { desc = 'Jump to start of line' }
)

vim.keymap.set(
    { 'n', 'x', 'o' }, 'gq',
    '<Cmd>lua MiniJump2d.start(MiniJump2d.builtin_opts.query)<CR>',
    { desc = 'Jump to a specific query' }
)
