local M = {}

local function regex_needs_semicolon(line)
	local clean = line:gsub("//.*$", ""):gsub("/%*.-%*/", ""):gsub("%s+$", "")
	if clean == "" then
		return false
	end

	local last_char = clean:sub(-1)
	if last_char:match("[;{},\\]") or last_char == ":" then
		return false
	end

	if clean:match("[+%-*/%%&|^=<>!]$") or clean:match("&&$") or clean:match("||$") then
		return false
	end

	if clean:match("^%s*#") then
		return false
	end

	local lower = clean:lower()
	if
		lower:match("^%s*if%s*%(.*%)%s*$")
		or lower:match("^%s*for%s*%(.*%)%s*$")
		or lower:match("^%s*while%s*%(.*%)%s*$")
		or lower:match("^%s*switch%s*%(.*%)%s*$")
		or lower:match("^%s*else%s*$")
		or lower:match("^%s*else%s+if.*$")
		or lower:match("^%s*do%s*$")
		or lower:match("^%s*case%s+.*$")
		or lower:match("^%s*default%s*:$")
		or lower:match("^%s*namespace%s+.*$")
		or lower:match('^%s*extern%s+".*"%s*$')
		or lower:match("^%s*public%s*:$")
		or lower:match("^%s*private%s*:$")
		or lower:match("^%s*protected%s*:$")
	then
		return false
	end

	local types = { "int", "float", "double", "char", "bool", "void", "auto", "std::", "size_t", "uint", "return" }
	for _, t in ipairs(types) do
		if clean:match("^%s*" .. t) then
			return true
		end
	end

	return clean:match("=%s*") ~= nil or clean:match("%(.*%)%s*$") ~= nil
end

function M.smart_semicolon()
	local bufnr = vim.api.nvim_get_current_buf()
	local line_num = vim.api.nvim_win_get_cursor(0)[1] - 1
	local line = vim.api.nvim_get_current_line()

	if regex_needs_semicolon(line) then
		return true
	end

	local has_ts, parser = pcall(vim.treesitter.get_parser, bufnr)
	if has_ts and parser then
		local trees = parser:parse(false)
		if trees and trees[1] then
			local root = trees[1]:root()
			local col = math.max(0, #line:gsub("%s+$", "") - 1)
			local curr = root:named_descendant_for_range(line_num, col, line_num, col)
			while curr do
				local node_type = curr:type()
				if node_type == "do_statement" and line:match("while%s*%(.*%)%s*$") then
					return true
				end
				if node_type == "compound_statement" or node_type == "function_definition" or node_type == "preproc_include" then
					break
				end
				curr = curr:parent()
			end
		end
	end

	return false
end

local function append_semicolon_eol()
	local line = vim.api.nvim_get_current_line()
	local clean = line:gsub("%s+$", "")
	if clean:sub(-1) ~= ";" then
		vim.api.nvim_set_current_line(clean .. ";")
	end
end

function M.setup_keymaps(bufnr)
	local actual_bufnr = (bufnr == true or bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr

	vim.keymap.set("i", "<CR>", function()
		if M.smart_semicolon() then
			return "<Esc>A<CR>"
		end
		return "<CR>"
	end, { buffer = actual_bufnr, expr = true, desc = "Smart Semicolon on Enter" })

	vim.keymap.set({ "n", "i" }, "<A-;>", append_semicolon_eol, {
		buffer = actual_bufnr,
		desc = "Append semicolon at EOL",
	})

	vim.api.nvim_create_autocmd("InsertLeave", {
		group = vim.api.nvim_create_augroup("cpp_smart_semicolon_" .. actual_bufnr, { clear = true }),
		buffer = actual_bufnr,
		callback = function()
			if M.smart_semicolon() then
				append_semicolon_eol()
			end
		end,
		desc = "Autofix semicolon on InsertLeave",
	})
end

return M
