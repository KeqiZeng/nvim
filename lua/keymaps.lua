vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local map = vim.keymap.set

map({ "n", "x", "o" }, "gh", "^", { desc = "Go to line start" })
map({ "n", "x", "o" }, "gl", "$", { desc = "Go to line end" })
map({ "n", "x", "o" }, "ge", "G", { desc = "Go to last line" })

map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })

map("n", "<backspace>", "<cmd>nohl<cr>", { desc = "Clear hlsearch" })
