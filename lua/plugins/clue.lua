vim.pack.add({
	{ src = "https://github.com/nvim-mini/mini.clue", version = "stable" },
})

vim.keymap.set({ "n", "x" }, "s", "<nop>", { desc = "MiniClue trigger" })

local clue = require("mini.clue")

local disabled_default_g_keymaps = { "g0", "gE", "gH", "gn", "gN", "gR", "gP", "gQ" }

local function enabled_g_clues()
	local disabled = {}
	for _, lhs in ipairs(disabled_default_g_keymaps) do
		disabled[lhs] = true
	end

	return vim.tbl_filter(function(item)
		return not disabled[item.keys]
	end, clue.gen_clues.g())
end

clue.setup({
	window = {
		config = {
			width = 50,
			border = "rounded",
			zindex = 100,
		},
		scroll_down = "<C-d>",
		scroll_up = "<C-u>",
	},
	triggers = {
		-- Marks
		{ mode = { "n", "x" }, keys = "'" },
		{ mode = { "n", "x" }, keys = "`" },

		-- Registers
		{ mode = { "n", "x" }, keys = '"' },
		{ mode = { "i", "c" }, keys = "<C-r>" },

		-- Window commands
		{ mode = "n", keys = "<C-w>" },

		-- `g` key
		{ mode = { "n", "x" }, keys = "g" },

		-- `z` key
		{ mode = { "n", "x" }, keys = "z" },

		-- `s` key
		{ mode = { "n", "x" }, keys = "s" },

		-- Leader triggers
		{ mode = { "n", "x" }, keys = "<leader>" },
		{ mode = { "n", "x" }, keys = "<localleader>" },

		-- Unimpaired
		{ mode = { "n", "x" }, keys = "[" },
		{ mode = { "n", "x" }, keys = "]" },
	},
	clues = {
		clue.gen_clues.marks(),
		clue.gen_clues.registers(),
		clue.gen_clues.windows({
			submode_move = false,
			submode_navigate = false,
			submode_resize = true,
		}),
		enabled_g_clues(),
		clue.gen_clues.z(),

		-- Leader groups
		{ mode = "n", keys = "<leader>f", desc = "Find" },
		-- { mode = "n", keys = "<leader>t", desc = "Toggle" },
		{ mode = { "n", "x" }, keys = "<leader>h", desc = "Hunks" },
		{ mode = { "n", "x" }, keys = "<leader>m", desc = "MultiCursor" },
		{ mode = "n", keys = "<leader>n", desc = "Notification" },

		-- MultiCursor submode
		{ mode = "n", keys = "<leader>mj", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mk", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mJ", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mK", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mn", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>ms", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mp", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mS", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>ma", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mr", postkeys = "<leader>m" },
		{ mode = "n", keys = "<leader>mA", postkeys = "<leader>m" },
	},
})
