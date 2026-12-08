vim.pack.add({
    'https://github.com/nvim-lualine/lualine.nvim'
})

local colors = require("catppuccin.palettes").get_palette("mocha")

local function lsp_name()
    local msg = "No Active Lsp"
    local buf_ft = vim.api.nvim_buf_get_option(0, "filetype")
    local clients = vim.lsp.get_clients()
    if next(clients) == nil then
        return msg
    end

    local active_clients = {}
    for _, client in ipairs(clients) do
        local filetypes = client.config.filetypes
        if filetypes and vim.fn.index(filetypes, buf_ft) ~= -1 then
            table.insert(active_clients, client.name)
        end
    end

    if #active_clients == 0 then
        return msg
    end

    return table.concat(active_clients, ", ")
end

local opts = {
  options = {
    component_separators = { left = '', right = '' },
  },
  always_show_tabline = false,
  sections = {
    lualine_a = { "mode" },
    lualine_b = {
      'branch',
      {
        'diff',
        source = function()
          if vim.b.minidiff_summary then
            local s = vim.b.minidiff_summary
            return {
              added = s.add,
              modified = s.change,
              removed = s.delete
            }
          end
          return nil
        end
      },
      'diagnostics',
    },
    lualine_c = {
      {
        lsp_name,
        icon = " LSP:",
        color = { fg = colors.lavender, gui = "bold" }
      },
    },
    lualine_x = {
      {
        'fileformat',
        color = { fg = colors.lavender }
      },
      {
        'encoding',
        color = { fg = colors.lavender }
      },
      {
        'filename',
        color = { fg = colors.lavender }
      },
      {
        'filesize',
        color = { fg = colors.lavender }
      },
    },
    lualine_y = { 'searchcount', 'progress' },
    lualine_z = { 'location' }
  },
  tabline = {
    lualine_a = {
      {
        'buffers',
        show_filename_only = true,
        mode = 2,
        buffers_color = {
            active = { bg = colors.lavender },
            inactive = { bg = colors.overlay0, fg = colors.text },
        },
        use_mode_colors = false,
        symbols = {
          modified = ' +', -- text to show when the buffer is modified
          alternate_file = '# ', -- text to show to identify the alternate file
          directory = ' ', -- text to show when the buffer is a directory
        },
      },
    }
  },
}

require("lualine").setup(opts)
