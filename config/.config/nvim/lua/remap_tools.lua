local M = {}

local function termcode(key)
	return vim.api.nvim_replace_termcodes(key, true, false, true)
end

local tab = termcode("<Tab>")
local esc = termcode("<Esc>")
local cr = termcode("<CR>")

function M.current_dir()
	if vim.bo.filetype == "oil" then
		local ok, oil = pcall(require, "oil")
		if ok then
			local dir = oil.get_current_dir()
			if dir and dir ~= "" then
				return dir
			end
		end
	end
	local dir = vim.fn.expand("%:p:h"):gsub("^oil://", "")
	return (dir ~= "" and vim.fn.isdirectory(dir) == 1) and dir or vim.fn.getcwd()
end

function M.open_warp(path)
	vim.system({ "open", "-a", "Warp", path or vim.fn.getcwd() }, { detach = true })
end

function M.open_finder(path)
	vim.system({ "open", path or vim.fn.getcwd() }, { detach = true })
end

function M.exit_to_file_path()
	local dir = M.current_dir()
	if dir ~= "" then
		local f = io.open(vim.env.HOME .. "/.file_nvim_quit", "w")
		if f then
			f:write(dir)
			f:close()
		end
	end
	vim.cmd("qa!")
end

function M.restart_lsp(client_name)
	local filter = client_name and { name = client_name } or nil
	local clients = vim.lsp.get_clients(filter)
	if #clients == 0 then
		vim.notify("No matching LSP clients running", vim.log.levels.INFO)
		return
	end

	local bufs = {}
	for _, client in ipairs(clients) do
		for bufnr in pairs(client.attached_buffers or {}) do
			bufs[bufnr] = true
		end
		client:stop()
	end

	vim.defer_fn(function()
		for bufnr in pairs(bufs) do
			if vim.api.nvim_buf_is_valid(bufnr) then
				vim.api.nvim_exec_autocmds("FileType", { buffer = bufnr })
			end
		end
		vim.notify(
			client_name and ("Restarted LSP: " .. client_name) or "All LSP clients restarted",
			vim.log.levels.INFO
		)
	end, 300)
end

vim.api.nvim_create_user_command("RestartLspServers", function(opts)
	M.restart_lsp(opts.args ~= "" and opts.args or nil)
end, { nargs = "?", desc = "Restart LSP clients" })

function M.clear_term(reset)
	vim.opt_local.scrollback = 1
	vim.cmd("startinsert")
	vim.api.nvim_feedkeys((reset == 1 and "reset" or "clear") .. cr, "t", false)
	vim.opt_local.scrollback = 10000
end

function M.manual_surround()
	local input = vim.fn.input(">")
	if input == "" then
		return
	end
	local input_end = input:gsub("%[", "]"):gsub("%(", ")"):gsub("%{", "}")
	local expr = esc .. "`>a" .. input_end .. esc .. "`<i" .. input .. esc .. "lm<`>m>"
	vim.api.nvim_feedkeys(expr, "xn", false)
end

function M.block_indent()
	local prev_expandtab = vim.o.expandtab
	if prev_expandtab then
		vim.o.expandtab = false
	end

	if vim.api.nvim_get_mode().mode ~= "\22" then
		vim.o.expandtab = prev_expandtab
		return
	end

	local function reach_back(input)
		local escaped = vim.fn.escape(input, "\\/.$^~[]{}()*+?|")
		if vim.fn.strchars(escaped) == 1 then
			escaped = "[" .. escaped .. "]"
		end
		vim.api.nvim_feedkeys(esc .. [[:silent g/\v%.l((]] .. escaped .. [[)|(^))/]] .. cr .. "N", "xn", false)
		vim.cmd("noh")
	end

	local function collect_positions()
		local positions = {}
		local count = vim.fn.searchcount().total
		for _ = 1, count do
			local pos = vim.api.nvim_win_get_cursor(0)
			table.insert(positions, { pos[1], pos[2] })
			vim.api.nvim_feedkeys(esc .. "n", "xn", false)
		end
		return positions
	end

	local function calc_tabs(col_cursor, col_pivot)
		if col_cursor >= col_pivot then
			return 0
		end
		local step = 4 - (col_cursor % 4)
		local pos = col_cursor + step
		local tabs = 1
		while pos < col_pivot do
			pos = pos + 4
			tabs = tabs + 1
		end
		return tabs
	end

	vim.api.nvim_feedkeys(esc .. [[:silent '<,'>g/\%V.\+/]] .. cr .. "n", "xn", false)
	local positions = collect_positions()
	local input = vim.fn.input(">")

	if input ~= "" then
		for i = #positions, 1, -1 do
			local coord = positions[i]
			vim.api.nvim_win_set_cursor(0, { coord[1], coord[2] })
			reach_back(input)
			local tabs_count = calc_tabs(vim.api.nvim_win_get_cursor(0)[2], coord[2])
			vim.api.nvim_feedkeys("i" .. string.rep(tab, tabs_count) .. esc .. "l", "xn", false)
		end
	end

	vim.cmd("noh")
	vim.o.expandtab = prev_expandtab
end

return M
