vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" }
})

require("catppuccin").setup({
  flavour = "mocha",
  styles = {
    keywords = { "italic" },
    functions = { "bold" },
  },
  custom_highlights = function(colors)
    return {
      ["@variable"] = { fg = colors.lavender },

      MiniJump = { bg = colors.red, fg = colors.base },
      MiniJump2dSpot = { bg = colors.base, fg = colors.red },

      MiniHipatternsTodo = { bg = colors.green, fg = colors.base },

      -- MiniTablineCurrent = { bg = colors.surface0, fg = colors.pink },
      -- MiniTablineVisible = { bg = colors.none, fg = colors.text },
      -- MiniTablineHidden = { bg = colors.none, fg = colors.overlay1 },
      -- MiniTablineModifiedCurrent = { bg = colors.surface0, fg = colors.pink },
      -- MiniTablineModifiedVisible = { bg = colors.none, fg = colors.text },
      -- MiniTablineModifiedHidden = { bg = colors.none, fg = colors.overlay1 },

      -- MiniStatuslineBranch = { bg = colors.surface1, fg = colors.pink },
      -- MiniStatuslineDiffAdd = { bg = colors.surface1, fg = colors.green },
      -- MiniStatuslineDiffChange = { bg = colors.surface1, fg = colors.yellow },
      -- MiniStatuslineDiffDelete = { bg = colors.surface1, fg = colors.red },
      -- MiniStatuslineDiagError = { bg = colors.surface1, fg = colors.red },
      -- MiniStatuslineDiagWarn = { bg = colors.surface1, fg = colors.yellow },
      -- MiniStatuslineDiagInfo = { bg = colors.surface1, fg = colors.sky },
      -- MiniStatuslineDiagHint = { bg = colors.surface1, fg = colors.teal },

      GitBlameText = { link = "Comment" },
    }
  end,
  integrations = {
    blink_cmp = true,
    markdown = true,
    mini = {
      enabled = true,
      indentscope_color = "pink",
    },
  },
  }
)

vim.cmd.colorscheme("catppuccin-nvim")
