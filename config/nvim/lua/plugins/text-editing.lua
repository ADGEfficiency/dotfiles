return {
	{ "dlyongemallo/diffview-plus.nvim" },

	{ "FooSoft/vim-argwrap" },
	{
		"folke/zen-mode.nvim",
		opts = {
			window = {
				backdrop = 1.0,
				width = 1.0,
				height = 1.0,
			},
			plugins = {
				options = {
					laststatus = 0,
				},
			},
		},
	},
	{
		"mbbill/undotree",
		config = function()
			-- Set undotree to focus when toggled
			vim.g.undotree_SetFocusWhenToggle = 1
			-- Disable automatic opening of the undotree diff window
			vim.g.undotree_DiffAutoOpen = 0
			-- Use short indicators in the undotree
			vim.g.undotree_ShortIndicators = 1
		end,
	},
	{
		"lukas-reineke/indent-blankline.nvim",
		opts = {
			indent = {
				char = "│",
				tab_char = "│",
			},
			scope = { enabled = false },
			exclude = {
				filetypes = {
					"help",
					"alpha",
					"dashboard",
					"neo-tree",
					"Trouble",
					"trouble",
					"lazy",
					"mason",
					"notify",
					"toggleterm",
					"lazyterm",
				},
			},
		},
		main = "ibl",
	},
	-- Text editing - Python
	{ "Vimjas/vim-python-pep8-indent" },
	--- Text editing - Markdown
	{ "dhruvasagar/vim-table-mode" },
	{ "bullets-vim/bullets.vim" },
	{ "mzlogin/vim-markdown-toc" },

	--- Text editing - HTML
	{ "Glench/Vim-Jinja2-Syntax" },
}
