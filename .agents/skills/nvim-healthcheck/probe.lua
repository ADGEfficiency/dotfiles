-- Prints facts about the running config. Used by check.sh.

local function section(title, lines)
	table.sort(lines)
	io.write("\n## ", title, "\n", #lines == 0 and "none" or table.concat(lines, "\n"), "\n")
end

local function check_parsers()
	local lines, seen = {}, {}
	for _, path in ipairs(vim.api.nvim_get_runtime_file("parser/*.so", true)) do
		local lang = vim.fn.fnamemodify(path, ":t:r")
		if not seen[lang] then
			seen[lang] = true
			local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
			if not ok then
				table.insert(lines, lang .. ": query error: " .. vim.split(query, "\n")[1])
			elseif not query then
				table.insert(lines, lang .. ": parser without highlight query (" .. path .. ")")
			end
		end
	end
	return lines
end

local function check_keymaps()
	local lines = {}
	for _, mode in ipairs({ "n", "x" }) do
		local maps = vim.tbl_filter(function(map)
			return not map.lhs:find("^<Plug>") and map.rhs ~= ""
		end, vim.list_extend(vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(0, mode)))
		local waits = {}
		for _, short in ipairs(maps) do
			for _, long in ipairs(maps) do
				if #long.lhs > #short.lhs and vim.startswith(long.lhs, short.lhs) then
					waits[short.lhs] = waits[short.lhs] or {}
					waits[short.lhs][long.lhs] = true
				end
			end
		end
		for lhs, longer in pairs(waits) do
			local keys = vim.tbl_keys(longer)
			table.sort(keys)
			table.insert(lines, mode .. " " .. lhs .. " waits for " .. table.concat(keys, " "))
		end
	end
	return lines
end

local function check_tools()
	local lines = {}
	for _, formatter in ipairs(require("conform").list_all_formatters()) do
		if not formatter.available then
			table.insert(lines, "formatter " .. formatter.name .. ": " .. (formatter.available_msg or "missing"))
		end
	end
	local lint = require("lint")
	for filetype, names in pairs(lint.linters_by_ft) do
		for _, name in ipairs(names) do
			local linter = lint.linters[name]
			linter = type(linter) == "function" and linter() or linter
			local cmd = linter and linter.cmd
			cmd = type(cmd) == "function" and cmd() or cmd
			if not cmd or vim.fn.executable(cmd) == 0 then
				table.insert(lines, "linter " .. name .. " (" .. filetype .. "): not on PATH")
			end
		end
	end
	for _, config in ipairs(vim.lsp.get_configs({ enabled = true })) do
		if type(config.cmd) == "table" and vim.fn.executable(config.cmd[1]) == 0 then
			table.insert(lines, "language server " .. config.name .. ": " .. config.cmd[1] .. " not on PATH")
		end
	end
	return lines
end

-- Expected warnings: unused providers and optional features
local noise = { "^vim.provider ", "setup {disabled}", "luarocks", "hererocks", "which%-key", "Suggestions disabled" }

local function is_noise(line)
	return vim.iter(noise):any(function(pattern)
		return line:find(pattern) ~= nil
	end)
end

local function check_health()
	vim.cmd("checkhealth")
	vim.wait(20000, function()
		return vim.bo.filetype == "checkhealth" and vim.fn.search("^vim.treesitter:", "nw") > 0
	end)
	local found, name = {}, ""
	for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
		name = line:match("^([%w_.%-]+):%s") or name
		if line:find("❌ ERROR", 1, true) or line:find("⚠️ WARNING", 1, true) then
			found[name .. " " .. line:sub(1, 180)] = true
		end
	end
	return vim.tbl_filter(function(line)
		return not is_noise(line)
	end, vim.tbl_keys(found))
end

vim.defer_fn(function()
	local messages = vim.trim(vim.fn.execute("messages"))
	section("Startup messages", messages == "" and {} or vim.split(messages, "\n"))
	for _, check in ipairs({
		{ "Parsers without highlighting", check_parsers },
		{ "Keymaps that wait", check_keymaps },
		{ "Missing tools", check_tools },
		{ "Checkhealth", check_health },
	}) do
		local ok, result = pcall(check[2])
		section(check[1], ok and result or { "CHECK FAILED: " .. result })
	end
	vim.cmd("qa!")
end, 3000)
