local mainMod = "SUPER"
-- Launch apps in their own systemd scope (uwsm-app, fast client of `uwsm app`)
local launchPrefix = "uwsm-app -- "

-- Number-row keys by keycode (AZERTY emits symbols without Shift): 1..9 => 10..18, 0 => 19
local function digitCode(d)
	return "code:" .. (d == 0 and 19 or (9 + d))
end

-- Workspaces per monitor: monitor id 0 -> 1..10, id 1 -> 11..20, ... (ids can change when plugging screens)
local function wsFor(i)
	local m = hl.get_active_monitor()
	return (m and m.id or 0) * 10 + i
end

-- Go to the workspace, bringing it to this monitor if it lives on another
local function focusHere(id)
	hl.dispatch(hl.dsp.focus({ workspace = id, on_current_monitor = true }))
end

-- One bind per number key with modifiers `mods`; fn(i) returns the action for workspace i
local function bindDigits(mods, fn, desc)
	for i = 1, NUM_WPM do
		hl.bind(mainMod .. mods .. " + " .. digitCode(i % 10), fn(i), i == 1 and { description = desc } or nil)
	end
end

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

-- Window manipulation
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exec_cmd("hyprctl kill"), { description = "Kill window (click)" })
hl.bind(mainMod .. " + W", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + D", hl.dsp.window.float({ action = "toggle" }), { description = "Floating / tiling" })
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.window.fullscreen({ mode = 1 }), { description = "Maximize" })
hl.bind(mainMod .. " + CTRL + J", hl.dsp.layout("togglesplit"), { description = "Toggle split" })

-- Change focus; a floating window that gets focus is raised
local function focusDir(direction)
	return function()
		hl.dispatch(hl.dsp.focus({ direction = direction }))
		local w = hl.get_active_window()
		if w and w.floating then
			hl.dispatch(hl.dsp.window.bring_to_top())
		end
	end
end
hl.bind(mainMod .. " + H", focusDir("left"), { description = "Focus left" })
hl.bind(mainMod .. " + L", focusDir("right"), { description = "Focus right" })
hl.bind(mainMod .. " + K", focusDir("up"), { description = "Focus up" })
hl.bind(mainMod .. " + J", focusDir("down"), { description = "Focus down" })
hl.bind("ALT + Tab", function()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "Next window" })

-- Move active window around workspaces & monitors
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }), { description = "Move window up" })
-- On a scrolling workspace left/right swap the column instead of merging into it
local function moveSide(direction)
	return function()
		local w = hl.get_active_window()
		if w and not w.floating and w.workspace and w.workspace.tiled_layout == "scrolling" then
			hl.dispatch(hl.dsp.layout("swapcol " .. direction))
		else
			hl.dispatch(hl.dsp.window.move({ direction = direction }))
		end
	end
end
hl.bind(mainMod .. " + SHIFT + L", moveSide("r"), { description = "Move window right" })
hl.bind(mainMod .. " + SHIFT + H", moveSide("l"), { description = "Move window left" })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }), { description = "Move window down" })
bindDigits(" + SHIFT", function(i)
	return function()
		-- Move without following, then focusHere: a workspace on another monitor comes here
		local id = wsFor(i)
		hl.dispatch(hl.dsp.window.move({ workspace = id, follow = false }))
		focusHere(id)
	end
end, "Move window to workspace")
bindDigits(" + SHIFT + ALT", function(i)
	return function()
		hl.dispatch(hl.dsp.window.move({ workspace = wsFor(i), follow = false }))
	end
end, "Move window to workspace (stay)")

-- Resize active window in 50 px steps
local function resizeBind(key, x, y, desc)
	hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.window.resize({ x = x, y = y, relative = true }), { repeating = true, description = desc })
end
resizeBind("H", -50, 0, "Narrower window")
resizeBind("J", 0, 50, "Taller window")
resizeBind("K", 0, -50, "Shorter window")
resizeBind("L", 50, 0, "Wider window")

-- Move & Resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { description = "Move window with the mouse" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { description = "Resize with the mouse" })

-- Zoom
local function zoom(delta)
	return function()
		local z = hl.get_config("cursor:zoom_factor") + delta
		hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, z)) } })
	end
end
hl.bind(mainMod .. " + Minus", zoom(-0.3), { repeating = true, description = "Zoom out" })
hl.bind(mainMod .. " + Plus", zoom(0.3), { repeating = true, description = "Zoom in" })
-- Numeric keypad (KP_Subtract / KP_Add)
hl.bind(mainMod .. " + code:82", zoom(-0.3), { repeating = true })
hl.bind(mainMod .. " + code:86", zoom(0.3), { repeating = true })

------------------
---- LAUNCHER ----
------------------

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(launchPrefix .. TERMINAL), { description = "Terminal" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER), { description = "Files" })
hl.bind(mainMod .. " + CTRL + T", hl.dsp.exec_cmd(launchPrefix .. EDITOR), { description = "Editor" })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(launchPrefix .. CALCULATOR), { description = "Calculator" })
hl.bind("XF86Calculator", hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind("CONTROL + SHIFT + Escape", hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"), { description = "System monitor (btop)" })
-- Copy / paste / cut that work the same in terminals and GUI apps
hl.bind(mainMod .. " + C", hl.dsp.send_shortcut({ mods = "CTRL", key = "Insert" }), { description = "Copy" })
hl.bind(mainMod .. " + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" }), { description = "Paste" })
hl.bind(mainMod .. " + X", hl.dsp.send_shortcut({ mods = "CTRL", key = "X" }), { description = "Cut" })

-- App launcher (wasdjy-bar)
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("qs ipc call panel toggle launcher"), { description = "App launcher" })
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("qs ipc call panel toggle themes"), { description = "themes" })
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs ipc call panel toggle powermenu"), { description = "Power menu" })
hl.bind(mainMod .. " + CTRL + SHIFT + B", hl.dsp.exec_cmd("~/.local/share/wasdjy/bin/wasdjy-background --next"), { description = "Next wallpaper" })
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("qs ipc call panel toggle yazi"), { description = "Yazi in bar" })

---------------------------
---- HARDWARE CONTROLS ----
---------------------------

-- Audio (-l 1 = 100 % max)
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Media
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%-"), { locked = true, repeating = true })

-------------------
---- UTILITIES ----
-------------------

-- Screen Capture
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("~/.local/share/wasdjy/bin/wasdjy-screenshot"), { description = "Screenshot of an area" })

-- Lock
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("loginctl lock-session"), { description = "Lock" })
-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------

-- Focus on workspace number
bindDigits("", function(i)
	return function()
		focusHere(wsFor(i))
	end
end, "Go to workspace")

-- Workspaces 11..20 (external monitor's), only if they exist and have windows
bindDigits(" + ALT", function(i)
	return function()
		local ws = hl.get_workspace(10 + i)
		if ws and ws.windows > 0 then
			hl.dispatch(hl.dsp.focus({ workspace = 10 + i }))
		end
	end
end, "Go to workspace 11-20")

-- Scroll through existing workspaces & monitors
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "m+1" }), { description = "Switch workspace" })
hl.bind(mainMod .. " + CONTROL + mouse_up", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + CONTROL + mouse_down", hl.dsp.focus({ workspace = "m+1" }))

-- Switch monitor (the numbers are already workspaces of the current monitor)
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ monitor = "+1" }), { description = "Switch monitor" })

-- Move the active window to the other monitor's active workspace (first unfocused one)
hl.bind(mainMod .. " + SHIFT + Tab", function()
	for _, m in ipairs(hl.get_monitors()) do
		if not m.focused and m.active_workspace then
			hl.dispatch(hl.dsp.window.move({ workspace = m.active_workspace.id }))
			return
		end
	end
end, { description = "Move window to the other monitor" })

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }), { description = "Send to scratchpad" })
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special(), { description = "Scratchpad" })
