vim.pack.add({
	{ src = "https://github.com/nvim-mini/mini.files", version = "stable" },
})

local files = require("mini.files")
local show_dotfiles = false

local hide_dotfiles = function(fs_entry)
	return not vim.startswith(fs_entry.name, ".")
end

files.setup({
	content = {
		filter = hide_dotfiles,
	},
	mappings = {
		go_in = "L",
		go_in_plus = "l",
		go_out = "H",
		go_out_plus = "h",
		reset = "-",
	},
	windows = {
		preview = true,
		width_focus = 20,
		width_nofocus = 12,
		width_preview = 60,
	},
})

local toggle_files = function(...)
	if not files.close() then
		files.open(...)
	end
end

vim.keymap.set("n", "<C-e>", toggle_files, { desc = "Toggle MiniFiles" })

local map_split = function(buf_id, lhs, direction)
	local rhs = function()
		local new_target_window

		vim.api.nvim_win_call(files.get_explorer_state().target_window, function()
			vim.cmd(direction .. " split")
			new_target_window = vim.api.nvim_get_current_win()
		end)

		files.set_target_window(new_target_window)
		files.go_in({ close_on_file = true })
	end

	vim.keymap.set("n", lhs, rhs, {
		buffer = buf_id,
		desc = "Split " .. direction,
	})
end

local toggle_dotfiles = function()
	show_dotfiles = not show_dotfiles

	files.refresh({
		content = {
			filter = show_dotfiles and files.default_filter or hide_dotfiles,
		},
	})
end

local yank_path = function()
	local path = (files.get_fs_entry() or {}).path

	if path == nil then
		return vim.notify("Cursor is not on valid entry")
	end

	vim.fn.setreg(vim.v.register, path)
end

vim.api.nvim_create_autocmd("User", {
	pattern = "MiniFilesBufferCreate",
	callback = function(args)
		local buf_id = args.data.buf_id
		local buf_map = function(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = buf_id, desc = desc })
		end

		map_split(buf_id, "gs", "belowright horizontal")
		map_split(buf_id, "gv", "belowright vertical")
		buf_map("g.", toggle_dotfiles, "Toggle dotfiles")
		buf_map("gr", files.refresh, "Refresh")
		buf_map("gy", yank_path, "Yank path")
	end,
})
