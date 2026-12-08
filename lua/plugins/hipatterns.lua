vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.hipatterns', version = 'stable' },
})

local hipatterns = require('mini.hipatterns')
hipatterns.setup({
  highlighters = {
    -- Highlight standalone 'FIXME', 'HACK', 'TODO', 'NOTE'
    fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
    hack  = { pattern = '%f[%w]()HACK()%f[%W]',  group = 'MiniHipatternsHack'  },
    todo  = { pattern = '%f[%w]()TODO()%f[%W]',  group = 'MiniHipatternsTodo'  },
    note  = { pattern = '%f[%w]()NOTE()%f[%W]',  group = 'MiniHipatternsNote'  },

    -- Highlight hex color strings (`#rrggbb`) using that color
    hex_color = hipatterns.gen_highlighter.hex_color(),
  },
})

vim.keymap.set("n", "]t", function()
    vim.fn.search("\\v<(FIXME|HACK|TODO|NOTE)>")
end, { noremap = true, desc = "Next TODOs" })

vim.keymap.set("n", "[t", function()
    vim.fn.search("\\v<(FIXME|HACK|TODO|NOTE)>", "b")
end, { noremap = true, desc = "Previous TODOs" })
