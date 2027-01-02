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

-- Shortcuts from a text file, one per line: id | keys | description | options | action
local BIND_LINE = "^%s*([%w_]+)%s*|%s*([^|]-)%s*|%s*([^|]-)%s*|%s*([^|]-)%s*|%s*(.-)%s*$"
local BIND_OPTIONS = { repeating = true, locked = true }

-- Number-row keys by keycode (AZERTY emits symbols without Shift): 1..9 => 10..18, 0 => 19
local function digitCode(d)
	return "code:" .. (d == 0 and 19 or (9 + d))
end

local function warn(text)
	hl.notification.create({ text = text, timeout = 10000 })
end

-- Binds one line and returns its id; errors if the line is wrong. `env` is what the action sees
local function bindLine(line, env)
	local id, keys, description, options, code = line:match(BIND_LINE)
	assert(id, "missing columns")
	local action = assert(load("return " .. code, id, "t", env))()
	assert(action, "unknown action")

	local opts = { description = description ~= "" and description or nil }
	for option in options:gmatch("[^,%s]+") do
		assert(BIND_OPTIONS[option], "unknown option")
		opts[option] = true
	end

	if keys:find("{n}", 1, true) then
		for i = 1, NUM_WPM do
			hl.bind((keys:gsub("{n}", digitCode(i % 10))), action(i), opts)
			opts.description = nil -- only the first one is listed
		end
	else
		hl.bind(keys, action, opts)
	end
	return id
end

-- Binds the shortcuts listed in `path`. `actions` are the names the action column can use,
-- besides the globals
function M.loadBinds(path, actions)
	local env = setmetatable(actions, { __index = _G })
	local loaded = {}

	local file = io.open(path)
	if file then
		for line in file:lines() do
			if not (line:match("^%s*$") or line:match("^%s*#")) then
				local ok, id = pcall(bindLine, line, env)
				if ok then
					loaded[id] = true
				else
					warn("binds.txt, invalid line: " .. line)
				end
			end
		end
		file:close()
	end

	-- never leave the session without a terminal to fix the file from
	if not loaded.terminal then
		warn("binds.txt has no terminal shortcut: using Super + Return")
		hl.bind("SUPER + Return", hl.dsp.exec_cmd(TERMINAL), { description = "Terminal" })
	end
end

return M
