vim.opt_local.foldenable = true
vim.opt_local.foldlevel = 6
-- Keep the current indent, so that = does not flatten nested lists
vim.opt_local.indentexpr = "-1"

-- Shift+Enter: new bullet, indented one level deeper (requires kitty keyboard protocol)
vim.keymap.set("i", "<S-CR>", "<Plug>(bullets-newline)<Plug>(bullets-demote)", { buffer = true, remap = true })
