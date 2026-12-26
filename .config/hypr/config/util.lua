-- Helpers shared by several config files
local M = {}

M.HOME = os.getenv("HOME")

-- Height of the hyprbars title bar (layouts.lua leaves room for it)
M.TITLEBAR = 36

-- true if the file exists (can be opened)
function M.exists(path)
	local f = io.open(path)
	if f then
		f:close()
		return true
	end
	return false
end

-- Terminal classes without anchors (misc.lua wraps them in parentheses, windowrules.lua in ^( )$)
M.TERMINAL_CLASSES = "kitty|ghostty|com\\.mitchellh\\.ghostty|[Kk]onsole|Alacritty|gnome-terminal|xfce[0-9]?-terminal"

return M
