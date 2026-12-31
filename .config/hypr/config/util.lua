-- Helpers shared by several config files
local M = {}

M.HOME = os.getenv("HOME")

-- Height of the hyprbars title bar (layouts.lua leaves room for it)
M.TITLEBAR = 30

-- Classes of apps with a header of their own (colored by wasdjy-theme): no hyprbars bar
M.OWN_HEADER_CLASSES = {
	"librewolf",
	"firefox",
	"brave-browser",
	"org.gnome.Nautilus",
	"org.gnome.TextEditor",
	"org.gnome.Calculator",
}

-- true if windows of this class get the hyprbars title bar when floating
function M.hasTitlebar(class)
	if not hl.plugin.hyprbars then
		return false
	end
	for _, own in ipairs(M.OWN_HEADER_CLASSES) do
		if class == own then
			return false
		end
	end
	return true
end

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
