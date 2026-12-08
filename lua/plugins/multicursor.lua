vim.pack.add({
	{ src = "https://github.com/jake-stewart/multicursor.nvim", version = "1.0" },
})

local mc = require("multicursor-nvim")
local map = vim.keymap.set

mc.setup()

-- Add or skip cursor above/below the main cursor.
map({ "n", "x" }, "<leader>mk", function()
	mc.lineAddCursor(-1)
end, { desc = "Add cursor above" })

map({ "n", "x" }, "<leader>mj", function()
	mc.lineAddCursor(1)
end, { desc = "Add cursor below" })

map({ "n", "x" }, "<leader>mK", function()
	mc.lineSkipCursor(-1)
end, { desc = "Skip cursor above" })

map({ "n", "x" }, "<leader>mJ", function()
	mc.lineSkipCursor(1)
end, { desc = "Skip cursor below" })

-- Add or skip adding a new cursor by matching word/selection.
map({ "n", "x" }, "<leader>mn", function()
	mc.matchAddCursor(1)
end, { desc = "Add cursor on next matched word or selection" })

map({ "n", "x" }, "<leader>ms", function()
	mc.matchSkipCursor(1)
end, { desc = "Skip cursor on next matched word or selection" })

map({ "n", "x" }, "<leader>mp", function()
	mc.matchAddCursor(-1)
end, { desc = "Add cursor on previous matched word or selection" })

map({ "n", "x" }, "<leader>mS", function()
	mc.matchSkipCursor(-1)
end, { desc = "Skip cursor on previous matched word or selection" })

map({ "n", "x" }, "<leader>ma", mc.matchAllAddCursors, {
	desc = "Add cursor on all matched words or selections",
})

-- Add and remove cursors with control + left click.
map("n", "<C-leftmouse>", mc.handleMouse, { desc = "Add cursor with mouse" })
map("n", "<C-leftdrag>", mc.handleMouseDrag, { desc = "Drag cursor with mouse" })
map("n", "<C-leftrelease>", mc.handleMouseRelease, { desc = "Release cursor with mouse" })

-- Easy way to add and remove cursors using the main cursor.
map({ "n", "x" }, "<C-q>", mc.toggleCursor, {
	desc = "Add or remove a cursor with main cursor",
})

map("n", "<leader>mr", mc.restoreCursors, { desc = "Restore all cursors" })
map("n", "<leader>mA", mc.alignCursors, { desc = "Align cursor columns" })

-- Append/insert for each line of visual selections.
map("x", "I", mc.insertVisual, { desc = "Insert for each line of visual selections" })
map("x", "A", mc.appendVisual, { desc = "Append for each line of visual selections" })

-- Match new cursors within visual selections by regex.
map("x", "m", mc.matchCursors, { desc = "Match new cursors within visual selections by regex" })

-- Jumplist support.
map({ "n", "x" }, "<C-i>", mc.jumpForward, { desc = "Jump forward" })
map({ "n", "x" }, "<C-o>", mc.jumpBackward, { desc = "Jump backward" })

-- Mappings defined in a keymap layer only apply when there are multiple cursors.
mc.addKeymapLayer(function(layer_set)
	layer_set({ "n", "x" }, "<C-k>", mc.prevCursor)
	layer_set({ "n", "x" }, "<C-j>", mc.nextCursor)
	layer_set({ "n", "x" }, "<C-x>", mc.deleteCursor)

	layer_set("n", "<C-e>", function()
		if not mc.cursorsEnabled() then
			mc.enableCursors()
		else
			mc.clearCursors()
		end
	end)
end)

local hl = vim.api.nvim_set_hl
hl(0, "MultiCursorCursor", { link = "Cursor" })
hl(0, "MultiCursorVisual", { link = "Visual" })
hl(0, "MultiCursorSign", { link = "SignColumn" })
hl(0, "MultiCursorMatchPreview", { link = "Search" })
hl(0, "MultiCursorDisabledCursor", { link = "Visual" })
hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
