return {
	{
		"nvim-mini/mini.nvim",
		version = false,
		-- Load before the plugins that use the icons, but after the colorscheme
		lazy = false,
		priority = 900,
		config = function()
			-- icons, also for plugins that expect nvim-web-devicons
			require("mini.icons").setup()
			require("mini.icons").mock_nvim_web_devicons()

			-- text editing
			require("mini.comment").setup()
			require("mini.surround").setup({
				mappings = {
					add = "sa", -- sa{motion}{char} - add surround (normal), sa{char} - visual
					delete = "ds", -- ds{char} - delete surround
					replace = "cs", -- cs{old}{new} - replace surround
					find = "sf", -- find surround to the right
					find_left = "sF", -- find surround to the left
					highlight = "sh", -- highlight surround
					update_n_lines = "sn", -- update n lines
				},
			})
			require("mini.trailspace").setup()

			-- utilities
			require("mini.misc").setup()
			require("mini.misc").setup_restore_cursor()
			require("mini.bufremove").setup()
			vim.api.nvim_create_user_command("BD", function()
				require("mini.bufremove").delete()
			end, {})
			-- The default prefixes hide gr (LSP references) and gx (open URL)
			require("mini.operators").setup({
				replace = { prefix = "gR" },
				exchange = { prefix = "gX" },
			})

			-- keymap for zoom
			vim.keymap.set("n", "<leader>z", function()
				require("mini.misc").zoom()
			end, { desc = "Zoom current buffer" })

			-- enhanced text objects
			require("mini.ai").setup({
				custom_textobjects = {
					-- Python text objects
					f = require("mini.ai").gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
					c = require("mini.ai").gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
					-- Markdown text objects
					h = require("mini.ai").gen_spec.treesitter({ a = "@markup.heading", i = "@markup.heading" }),
					-- Code blocks in markdown
					b = require("mini.ai").gen_spec.pair("```", "```", { type = "non-balanced" }),
				},
			})

			-- visual
			require("mini.hipatterns").setup({
				highlighters = {
					todo = { pattern = "TODO", group = "DiagnosticInfo" },
					hack = { pattern = "HACK", group = "DiagnosticInfo" },
					warn = { pattern = "WARN", group = "DiagnosticInfo" },
					perf = { pattern = "PERF", group = "DiagnosticInfo" },
					note = { pattern = "NOTE", group = "DiagnosticInfo" },
					test = { pattern = "TEST", group = "DiagnosticInfo" },
					fix = { pattern = "FIX", group = "DiagnosticInfo" },
					fixme = { pattern = "FIXME", group = "DiagnosticInfo" },
				},
			})
		end,
	},
}
