-- Actions for the shortcuts. Keys and descriptions live in ~/.config/hypr/binds.txt
local util = require("config.util")

-- Launch apps in their own systemd scope (uwsm-app, fast client of `uwsm app`)
local launchPrefix = "uwsm-app -- "

-- What the action column of binds.txt can call
local actions = {}

function actions.exec(command)
	return hl.dsp.exec_cmd(command)
end

function actions.launch(app)
	return hl.dsp.exec_cmd(launchPrefix .. app)
end

-- A global function defined by a module loaded later (looked up when the key is pressed)
function actions.call(name)
	return function()
		if _G[name] then
			_G[name]()
		end
	end
end

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

-- Change focus; a floating window that gets focus is raised
function actions.focusDir(direction)
	return function()
		hl.dispatch(hl.dsp.focus({ direction = direction }))
		local w = hl.get_active_window()
		if w and w.floating then
			hl.dispatch(hl.dsp.window.bring_to_top())
		end
	end
end

function actions.nextWindow()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end

-- On a scrolling workspace left/right swap the column instead of merging into it
function actions.moveSide(direction)
	return function()
		local w = hl.get_active_window()
		if w and not w.floating and w.workspace and w.workspace.tiled_layout == "scrolling" then
			hl.dispatch(hl.dsp.layout("swapcol " .. direction))
		else
			hl.dispatch(hl.dsp.window.move({ direction = direction }))
		end
	end
end

-- Resize active window by x, y pixels
function actions.resize(x, y)
	return hl.dsp.window.resize({ x = x, y = y, relative = true })
end

-- Zoom
function actions.zoom(delta)
	return function()
		local z = hl.get_config("cursor:zoom_factor") + delta
		hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, z)) } })
	end
end

-------------------------------
---- WORKSPACES & MONITORS ----
-------------------------------

-- Workspaces per monitor: monitor id 0 -> 1..10, id 1 -> 11..20, ... (ids can change when plugging screens)
local function wsFor(i)
	local m = hl.get_active_monitor()
	return (m and m.id or 0) * 10 + i
end

-- Go to the workspace, bringing it to this monitor if it lives on another
local function focusHere(id)
	hl.dispatch(hl.dsp.focus({ workspace = id, on_current_monitor = true }))
end

-- The ones below are used with {n}: they get the number and return the action

function actions.goToWorkspace(i)
	return function()
		focusHere(wsFor(i))
	end
end

-- Workspaces 11..20 (external monitor's), only if they exist and have windows
function actions.goToExternalWorkspace(i)
	return function()
		local ws = hl.get_workspace(10 + i)
		if ws and ws.windows > 0 then
			hl.dispatch(hl.dsp.focus({ workspace = 10 + i }))
		end
	end
end

function actions.moveToWorkspace(i)
	return function()
		-- Move without following, then focusHere: a workspace on another monitor comes here
		local id = wsFor(i)
		hl.dispatch(hl.dsp.window.move({ workspace = id, follow = false }))
		focusHere(id)
	end
end

function actions.moveToWorkspaceStay(i)
	return function()
		hl.dispatch(hl.dsp.window.move({ workspace = wsFor(i), follow = false }))
	end
end

-- Move the active window to the other monitor's active workspace (first unfocused one)
function actions.moveToOtherMonitor()
	for _, m in ipairs(hl.get_monitors()) do
		if not m.focused and m.active_workspace then
			hl.dispatch(hl.dsp.window.move({ workspace = m.active_workspace.id }))
			return
		end
	end
end

util.loadBinds(util.HOME .. "/.config/hypr/binds.txt", actions)
