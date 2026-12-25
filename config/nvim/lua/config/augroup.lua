-- Augroups

-- Highlight when yanking
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight on yank",
	group = vim.api.nvim_create_augroup("yank-highlight", { clear = true }),
	callback = function()
		vim.hl.on_yank({ higroup = "Search", timeout = 200 })
	end,
})

-- Filetype Specific

-- Neovim only detects .jinja
vim.filetype.add({ extension = { j2 = "jinja", jinja2 = "jinja" } })

-- .bats
-- Set the filetype for *.bats files to sh
vim.cmd("au BufRead,BufNewFile *.bats setfiletype sh")

-- .env
-- Detect .env-* files and set their filetype to sh
vim.cmd([[
augroup filetype_env
  autocmd!
  autocmd BufRead,BufNewFile .env-* setfiletype sh
  autocmd BufRead,BufNewFile .env.* setfiletype sh
augroup END
]])

-- .md
vim.opt.spell = false
local markdown_group = vim.api.nvim_create_augroup("markdown", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	group = markdown_group,
	callback = function(ev)
		-- LSP hover floats are markdown scratch buffers
		if vim.bo[ev.buf].buftype ~= "" then
			return
		end
		vim.opt_local.syntax = "markdown"
		vim.opt_local.spell = true
		vim.opt_local.spelllang = { "en_nz" }
		vim.opt_local.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"
		vim.opt_local.autoindent = false
		vim.opt_local.smartindent = false
		vim.opt_local.expandtab = true
		vim.opt_local.conceallevel = 0
	end,
})

-- .py
vim.api.nvim_create_augroup("NoSpellForCode", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
	group = "NoSpellForCode",
	pattern = { "python", "go" },
	callback = function()
    vim.opt_local.spell = false
    if vim.bo.filetype == "python" then
      vim.opt_local.colorcolumn = "88"
    end
  end
})
