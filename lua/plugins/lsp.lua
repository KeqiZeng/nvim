vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
})

local lsps = {
	"bashls",
	"clangd",
	"neocmake",
	"cssls",
	"html",
	"jsonls",
	"eslint",
	"fish_lsp",
	"gopls",
	"lua_ls",
	"stylua",
	"ty",
	"ruff",
	"rust_analyzer",
	"tombi",
	"tinymist",
	"yamlls",
}

vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
})

for _, lhs in ipairs({ "gra", "gri", "grn", "grr", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
	pcall(vim.keymap.del, "x", lhs)
end

vim.lsp.enable(lsps)

vim.diagnostic.config({
	virtual_text = false,
	virtual_lines = {
		current_line = true,
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.HINT] = " ",
			[vim.diagnostic.severity.INFO] = " ",
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local bufnr = args.buf

		vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

		local opts = { buffer = bufnr, noremap = true, silent = false }
		local function set_opts(desc)
			opts.buffer = bufnr
			opts.desc = desc
			return opts
		end

		local pick = require("mini.extra").pickers
		local common_mappings = {
			choose_in_split = "<C-s>",
			choose_in_tabpage = "<C-t>",
			choose_in_vsplit = "<C-v>",
			choose_marked = "<C-CR>",
			toggle_preview = "<Tab>",
		}
		vim.keymap.set("n", "gd", function()
			pick.lsp({ scope = "definition" }, {
				mappings = common_mappings,
			})
		end, set_opts("Go to definition"))

		vim.keymap.set("n", "gD", function()
			pick.lsp({ scope = "declaration" }, {
				mappings = common_mappings,
			})
		end, set_opts("Go to declaration"))

		vim.keymap.set("n", "gy", function()
			pick.lsp({ scope = "type_definition" }, {
				mappings = common_mappings,
			})
		end, set_opts("Go to type definition"))

		vim.keymap.set("n", "gi", function()
			pick.lsp({ scope = "implementation" }, {
				mappings = common_mappings,
			})
		end, set_opts("Go to implementation"))

		vim.keymap.set("n", "gr", function()
			pick.lsp({ scope = "references" }, {
				mappings = common_mappings,
			})
		end, set_opts("Go to references"))

		vim.keymap.set("n", "<leader>fs", function()
			pick.lsp({ scope = "document_symbol" }, {
				mappings = common_mappings,
			})
		end, set_opts("Find document symbols"))

		vim.keymap.set("n", "<leader>fS", function()
			pick.lsp({ scope = "workspace_symbol" }, {
				mappings = common_mappings,
			})
		end, set_opts("Find workspace symbols"))

		vim.keymap.set("n", "<leader>fd", function()
			pick.diagnostic({ scope = "current" }, {
				mappings = common_mappings,
			})
		end, set_opts("Find document diagnostics"))

		vim.keymap.set("n", "<leader>fD", function()
			pick.diagnostic(nil, {
				mappings = common_mappings,
			})
		end, set_opts("Find workspace diagnostics"))

		vim.keymap.set("n", "K", vim.lsp.buf.hover, set_opts("Hover"))
		vim.keymap.set("n", "H", vim.lsp.buf.signature_help, set_opts("Show signature help"))
		vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, set_opts("Rename"))
		vim.keymap.set("n", "<leader>a", vim.lsp.buf.code_action, set_opts("Code actions"))
		vim.keymap.set("n", "<leader>x", vim.lsp.codelens.run, set_opts("Run CodeLens"))
	end,
})
