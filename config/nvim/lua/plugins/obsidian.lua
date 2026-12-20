return {
	-- "obsidian-nvim/obsidian.nvim",
	"epwalsh/obsidian.nvim",
	enabled = false,
	version = "*",
	lazy = true,
	ft = "markdown",
	dependencies = {
		-- Required.
		"nvim-lua/plenary.nvim",
	},
	config = function(_, opts)
		opts.mappings = require("obsidian.config").MappingOpts.default()
		opts.mappings["<cr>"] = { action = "<Nop>", opts = { buffer = true, desc = "Do nothing" } }
		require("obsidian").setup(opts)
	end,
	opts = {
		workspaces = {
			{
				name = "personal",
				path = "~/personal",
			},
		},
		ui = { enable = false },
		completion = {
			nvim_cmp = false,
			blink = true,
			min_chars = 2,
			create_new = false,
		},
		legacy_commands = false,
		hl_groups = {
			-- The options are passed directly to `vim.api.nvim_set_hl()`. See `:help nvim_set_hl`.
			ObsidianTodo = { fg = "NONE", bg = "NONE" },
		},
		frontmatter = {
			func = function(note)
				-- Add the title of the note as an alias.
				if note.title then
					note:add_alias(note.title)
				end
				local out = { id = note.id, aliases = note.aliases, tags = note.tags }

				-- `note.metadata` contains any manually added fields in the frontmatter.
				-- So here we just make sure those fields are kept in the frontmatter.
				if note.metadata ~= nil and not vim.tbl_isempty(note.metadata) then
					for k, v in pairs(note.metadata) do
						out[k] = v
					end
				end

				return out
			end,
		},
	},
}
