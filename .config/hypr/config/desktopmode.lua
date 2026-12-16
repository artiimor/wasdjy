-- Per-workspace layout: tiling, floating (desktop mode) or scrolling. Super+Alt+D cycles it.
-- The base layout of numbered workspaces is desktop-layout-default (tiling if missing); named
-- ones (e.g. gaming) are tiling. Only exceptions are stored (desktop-workspaces-default).
local util = require("config.util")
local STATE = util.HOME .. "/.local/state/"
local exceptionsFile = STATE .. "desktop-workspaces-default"
local defaultFile = STATE .. "desktop-layout-default"

local function readLines(path)
	local set, fh = {}, io.open(path)
	if fh then
		for name in fh:lines() do
			if name ~= "" then
				set[name] = true
			end
		end
		fh:close()
	end
	return set
end

local function writeLines(path, lines)
	local out = io.open(path, "w")
	if not out then
		return
	end
	for _, name in ipairs(lines) do
		out:write(name, "\n")
	end
	out:close()
end

-- Super+Alt+D order (also the list of valid layouts)
local NEXT = { tiling = "floating", floating = "scrolling", scrolling = "tiling" }
local defaultLayout = next(readLines(defaultFile))
defaultLayout = NEXT[defaultLayout] and defaultLayout or "tiling"

local function base(name)
	if not tonumber(name) then
		return "tiling"
	end
	return defaultLayout
end

local exceptions = {}
for line in pairs(readLines(exceptionsFile)) do
	local name, layout = line:match("^(.*) (%a+)$")
	if not NEXT[layout] then
		name = line
		layout = base(name) == "floating" and "tiling" or "floating"
	end
	exceptions[name] = layout
end

local function layoutOf(name)
	return exceptions[name] or base(name)
end

-- Does this workspace float? (desktop mode)
local function isDesktop(name)
	return layoutOf(name) == "floating"
end

local function save()
	local lines = {}
	for name, layout in pairs(exceptions) do
		lines[#lines + 1] = name .. " " .. layout
	end
	writeLines(exceptionsFile, lines)
end

-- Size of new windows as a fraction of the screen (logical pixels)
local OPEN_SIZE = 0.65

-- "desktop" tag: windows we made float, so ones floating by a window rule (Dolphin...) aren't tiled back
local function hasTag(w, tag)
	local tags = type(w.tags) == "table" and table.concat(w.tags, " ") or (w.tags or "")
	return (" " .. tags .. " "):find(" " .. tag .. " ", 1, true) ~= nil
end

-- Height of the hyprbars bar: it is drawn above w.at
local TITLEBAR = 28

-- Usable area for a floating window (x, y, w, h): no reserved bars, room for the title bar
local function usableArea(m)
	local r = m.reserved
	return m.x + r.left,
		m.y + r.top + TITLEBAR,
		math.floor(m.width / m.scale) - r.left - r.right,
		math.floor(m.height / m.scale) - r.top - r.bottom - TITLEBAR
end

-- Fits a window that just became floating into the usable area (called from window.update_state)
local function fitOnScreen(w)
	local m = w and w.floating and w.monitor
	if not m then
		return
	end
	local left, top, areaW, areaH = usableArea(m)
	local x, y, width, height = w.at.x, w.at.y, w.size.x, w.size.y
	if x >= left and y >= top and x + width <= left + areaW and y + height <= top + areaH then
		return
	end
	width, height = math.min(width, areaW), math.min(height, areaH)
	x = math.max(left, math.min(x, left + areaW - width))
	y = math.max(top, math.min(y, top + areaH - height))
	-- resize first: it keeps the centre and changes w.at
	hl.dispatch(hl.dsp.window.resize({ x = width, y = height, window = w }))
	hl.dispatch(hl.dsp.window.move({ x = x, y = y, window = w }))
end

local function makeFloat(w, center)
	if w.floating then
		return
	end
	hl.dispatch(hl.dsp.window.float({ action = "enable", window = w }))
	hl.dispatch(hl.dsp.window.tag({ tag = "+desktop", window = w }))
	if center then
		local m = w.monitor
		if m then
			hl.dispatch(hl.dsp.window.resize({
				x = math.floor(m.width / m.scale * OPEN_SIZE),
				y = math.floor(m.height / m.scale * OPEN_SIZE),
				window = w,
			}))
		end
		hl.dispatch(hl.dsp.window.center({ window = w }))
	end
end

local function makeTiled(w)
	if not hasTag(w, "desktop") then
		return
	end
	hl.dispatch(hl.dsp.window.tag({ tag = "-desktop", window = w }))
	hl.dispatch(hl.dsp.window.float({ action = "disable", window = w }))
end

-- Adapt the window to its workspace's mode (floating in desktop mode, otherwise tiling)
local function applyMode(w, ws, center)
	if isDesktop(ws.name) then
		makeFloat(w, center)
	else
		makeTiled(w)
	end
end

-- Sets the tiled layout of the workspace with a workspace rule
local function applyLayout(ws)
	if ws.special then
		return
	end
	hl.workspace_rule({
		workspace = tonumber(ws.name) and ws.name or "name:" .. ws.name,
		layout = layoutOf(ws.name) == "scrolling" and "scrolling" or "dwindle",
	})
end
hl.on("workspace.created_early", applyLayout)

-- Layout and windows of a workspace after its layout changes
local function applyWorkspace(ws, center)
	if ws.special then
		return
	end
	applyLayout(ws)
	local windows = hl.get_workspace_windows(ws)
	for _, w in ipairs(windows) do
		-- If it was alone it filled the whole screen: give it the size of new windows
		applyMode(w, ws, center and #windows == 1)
	end
end

hl.on("window.update_state", function(w, changes)
	if changes and changes.float ~= nil then
		fitOnScreen(w)
	end
end)

hl.on("window.open", function(w)
	if w.workspace and isDesktop(w.workspace.name) then
		makeFloat(w, true)
	end
end)

-- A window moving between workspaces adapts to the target's mode (specials are left alone)
hl.on("window.move_to_workspace", function(w, ws)
	ws = ws or w.workspace
	if not ws or ws.special then
		return
	end
	applyMode(w, ws)
end)

hl.bind("SUPER + ALT + D", function()
	local ws = hl.get_active_workspace()
	if not ws then
		return
	end
	local layout = NEXT[layoutOf(ws.name)]
	exceptions[ws.name] = layout ~= base(ws.name) and layout or nil
	save()
	applyWorkspace(ws, true)
end, { description = "Cycle workspace layout" })

-- Global for the Quickshell menu: sets the base layout and drops the exceptions.
-- Returns a no-op dispatcher because `hyprctl dispatch` wraps the call in hl.dispatch().
function DesktopSetDefaultLayout(name)
	if NEXT[name] then
		defaultLayout = name
		writeLines(defaultFile, { name })
		exceptions = {}
		save()
		for _, ws in ipairs(hl.get_workspaces()) do
			applyWorkspace(ws, false)
		end
	end
	return function() end
end

-- On load every workspace gets its layout
for _, ws in ipairs(hl.get_workspaces()) do
	applyLayout(ws)
end

-- Raise floating and maximized windows on click (follow_mouse = 1 focuses on hover but doesn't raise)
local function raise(w)
	if w.fullscreen == 0 then
		if w.floating then
			hl.dispatch(hl.dsp.window.bring_to_top()) -- w is the active one
		end
		return
	end
	-- bring_to_top doesn't lift a maximized window above floaters opened over it; re-maximizing does
	if not w.workspace then
		return
	end
	for _, o in ipairs(hl.get_workspace_windows(w.workspace)) do
		if o.allowed_over_fullscreen and o.visible and not o.pinned and o.address ~= w.address then
			-- Save the mode first: after the unset w.fullscreen is 0 (real fullscreen)
			local mode = w.fullscreen == 1 and "maximized" or "fullscreen"
			hl.dispatch(hl.dsp.window.fullscreen({ mode = mode, action = "unset", window = w }))
			hl.dispatch(hl.dsp.window.fullscreen({ mode = mode, action = "set", window = w }))
			return
		end
	end
end

hl.bind("mouse:272", function()
	local active = hl.get_active_window()
	if active then
		raise(active)
	end
end, { non_consuming = true, transparent = true, ignore_mods = true })

-- Title bar on floating windows: the official hyprbars plugin, built by hyprpm and loaded in
-- autostart.lua. After a Hyprland upgrade rebuild it with wasdjy-update (or `hyprpm update`).
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]

-- Also draws the button glyphs (Nerd Font)
local BAR_FONT = "JetBrainsMono Nerd Font Propo"

if hl.plugin.hyprbars then
	local BAR_TEXT = THEME_FG or "rgba(d9d6e6ff)"
	hl.config({
		plugin = {
			hyprbars = {
				bar_height = TITLEBAR,
				bar_color = THEME_BG,
				col = { text = BAR_TEXT },
				bar_text_font = BAR_FONT,
				bar_text_size = 11,
				bar_padding = 10,
				bar_button_padding = 8,
				bar_buttons_alignment = "right",
				inactive_button_color = "rgba(00000000)",
				bar_part_of_window = true,
				bar_precedence_over_border = true,
				on_double_click = MAXIMIZE,
			},
		},
	})
	local CLOSE = [[hyprctl dispatch 'hl.dsp.window.close()']]
	-- Added right to left
	for _, button in ipairs({ { "󰅖", CLOSE }, { "󰝣", MAXIMIZE } }) do
		hl.plugin.hyprbars.add_button({ bg_color = "rgba(00000000)", fg_color = BAR_TEXT, size = 24, icon = button[1], action = button[2] })
	end
	-- No bar on tiled windows
	hl.window_rule({ match = { float = false }, ["hyprbars:no_bar"] = true })
end
