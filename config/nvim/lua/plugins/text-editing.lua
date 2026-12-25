return {
	{ "dlyongemallo/diffview-plus.nvim" },

	{ "FooSoft/vim-argwrap" },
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
	--- Text editing - Markdown
	{
		"dhruvasagar/vim-table-mode",
		init = function()
			-- The default <leader>t prefix delays the undotree keymap
			vim.g.table_mode_map_prefix = "<leader><Bar>"
		end,
	},
	{ "bullets-vim/bullets.vim" },
	{ "mzlogin/vim-markdown-toc" },
}
