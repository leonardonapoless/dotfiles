-- System checks (runs once at startup)

local function warn(msg, opts)
	vim.notify(msg, vim.log.levels.WARN, opts)
end

local os_checks = {
	Linux = {
		clipboard = function()
			if vim.fn.executable("xclip") == 0 and vim.fn.executable("wl-paste") == 0 then
				warn("xclip or wl-paste not installed", { title = "System Clipboard Unavailable" })
			end
		end,
	},
}

local checks = os_checks[vim.uv.os_uname().sysname]
if checks then
	for _, check in pairs(checks) do
		check()
	end
end
