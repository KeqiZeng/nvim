local opt = vim.opt

-- Enable scrolloff
opt.scrolloff = 5
opt.sidescrolloff = 5

-- Disable conceal
opt.conceallevel = 0

-- Sync with system clipboard
opt.clipboard = "unnamedplus"

-- Show trailing whitespace
opt.list = true
-- opt.listchars = "trail:▫"
opt.listchars = "trail:▫,tab:  "

-- Indent
opt.autoindent = true  -- copy indent from current line when starting a new line
opt.smartindent = true -- add extra indent when it makes sense (e.g. after '{')
opt.shiftround = true  -- round indent to multiple of shiftwidth
opt.shiftwidth = 4     -- size of an indent (used for >> and << commands)

-- Tab
opt.expandtab = true -- use spaces instead of tabs
opt.tabstop = 4      -- number of spaces that a <Tab> counts for
opt.softtabstop = 4  -- number of spaces that a <Tab> counts for while performing editing operations
opt.smarttab = true  -- <Tab> in front of a line inserts blanks according to shiftwidth

opt.winborder = "rounded"
