return {
	"obsidian-nvim/obsidian.nvim",
	version = "3.*",
	lazy = true,
	ft = "markdown",
	init = function()
		-- The defaults take over <CR>, <C-a>, <C-x>, ]o and [o
		vim.g.obsidian_default_keymap = false
	end,
	opts = {
		workspaces = {
			{
				name = "personal",
				path = "~/personal",
			},
		},
		ui = { enable = false },
		footer = { enabled = false },
		completion = {
			min_chars = 2,
			create_new = false,
		},
		legacy_commands = false,
		templates = { folder = "area/obsidian" },
		note_id_func = function(title, path)
			return require("obsidian.builtin").title_id(title, path)
		end,
		callbacks = {
			enter_note = function()
				vim.keymap.set("n", "<cr>", "<Nop>", { buffer = true, desc = "Do nothing" })
				vim.keymap.set("n", "gf", function()
					return require("obsidian.api").cursor_link() and "<cmd>Obsidian follow_link<cr>" or "gf"
				end, { buffer = true, expr = true, desc = "Go to file" })
				vim.keymap.set("n", "<leader>ch", "<cmd>Obsidian toggle_checkbox<cr>", { buffer = true, desc = "Toggle Checkbox" })
			end,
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
