return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		dependencies = {
			"windwp/nvim-ts-autotag",
			{
				"nvim-treesitter/nvim-treesitter-textobjects",
				branch = "main",
				opts = {},
			},
		},
		config = function()
			local treesitter = require("nvim-treesitter")
			treesitter.setup({})

			-- Markdown fence names that don't match the parser name.
			vim.treesitter.language.register("c_sharp", { "csharp", "c#" })
			vim.treesitter.language.register("gdscript", { "gd", "godot" })

			treesitter.install({
				"c",
				"lua",
				"rust",
				"python",
				"html",
				"javascript",
				"bash",
				"markdown",
				"markdown_inline",
				"c_sharp",
				"gdscript",
				"godot_resource",
				"gdshader",
				"css",
				"diff",
				"dockerfile",
				"fish",
				"gitcommit",
				"go",
				"gomod",
				"htmldjango",
				"jinja",
				"jinja_inline",
				"json",
				"make",
				"sql",
				"toml",
				"typescript",
				"xml",
				"yaml",
			})

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
				callback = function(event)
					local lang = vim.treesitter.language.get_lang(event.match)
					if not lang or not vim.treesitter.language.add(lang) then
						return
					end
					-- Without queries there are no highlights, so leave Vim syntax on
					if not vim.treesitter.query.get(lang, "highlights") then
						return
					end

					vim.treesitter.start(event.buf, lang)
					for key, query in pairs({ ib = "@block.inner", ab = "@block.outer" }) do
						vim.keymap.set({ "x", "o" }, key, function()
							require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
						end, { buffer = event.buf })
					end
				end,
			})
		end,
	},
	{

		"windwp/nvim-ts-autotag",
		config = function()
			require("nvim-ts-autotag").setup()
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		config = function()
			require("treesitter-context").setup({
				enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
				max_lines = 1, -- How many lines the window should span. Values <= 0 mean no limit.
				min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
				line_numbers = true,
				multiline_threshold = 20, -- Maximum number of lines to show for a single context
				trim_scope = "outer", -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
				mode = "cursor", -- Line used to calculate context. Choices: 'cursor', 'topline'
				-- Separator between context and content. Should be a single character string, like '-'.
				-- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
				separator = nil,
				zindex = 20, -- The Z-index of the context window
				on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
			})
		end,
	},
}
