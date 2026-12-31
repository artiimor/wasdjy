-- Per-workspace layout: tiling, floating (desktop mode) or scrolling. Super+Alt+D cycles it.
-- Numbered workspaces use the default layout (tiling if unset); named ones (e.g. gaming) are always
-- tiling. Only workspaces that differ from their base are stored ("layoutExceptions").
local util = require("config.util")

local STATE_DIR = util.HOME .. "/.local/state/"
local EXCEPTIONS_FILE = STATE_DIR .. "desktop-workspaces-default"
local DEFAULT_LAYOUT_FILE = STATE_DIR .. "desktop-layout-default"
local NEXT_LAYOUT = { tiling = "floating", floating = "scrolling", scrolling = "tiling" } -- Super+Alt+D order

---------------------------------------------------------------- files

local function readLines(path)
  local lines, file = {}, io.open(path)
  if file then
    for line in file:lines() do
      if line ~= "" then
        lines[#lines + 1] = line
      end
    end
    file:close()
  end
  return lines
end

local function writeLines(path, lines)
  local file = io.open(path, "w")
  if file then
    for _, line in ipairs(lines) do
      file:write(line, "\n")
    end
    file:close()
  end
end

---------------------------------------------------------------- state

local defaultLayout = readLines(DEFAULT_LAYOUT_FILE)[1]
if not NEXT_LAYOUT[defaultLayout] then
  defaultLayout = "tiling"
end

local layoutExceptions = {} -- workspace name -> layout, only where it differs from the base
for _, line in ipairs(readLines(EXCEPTIONS_FILE)) do
  local name, layout = line:match("^(.*) (%a+)$")
  if NEXT_LAYOUT[layout] then
    layoutExceptions[name] = layout
  end
end

local function baseLayoutOf(name)
  return tonumber(name) and defaultLayout or "tiling"
end

local function layoutOf(name)
  return layoutExceptions[name] or baseLayoutOf(name)
end

local function saveLayouts()
  local lines = {}
  for name, layout in pairs(layoutExceptions) do
    lines[#lines + 1] = name .. " " .. layout
  end
  writeLines(EXCEPTIONS_FILE, lines)
end
saveLayouts() -- on load: drops invalid lines

---------------------------------------------------------------- windows

-- Magnet: a floating window dragged with the mouse sticks to other windows and to the screen edges
hl.config({
  general = {
    snap = { enabled = true, window_gap = 15, monitor_gap = 15, respect_gaps = true },
  },
})

-- Placement, "main + side": a window that just became floating takes the first free slot
--   +-----------+-----+
--   |           |  2  |
--   |     1     +-----+
--   |           |  3  |
--   +-----------+-----+
-- true if the centre of some window is inside the slot
local function isTaken(slot, windows)
  for _, window in ipairs(windows) do
    local x, y = window.at.x + window.size.x / 2, window.at.y + window.size.y / 2
    if x >= slot.x and x < slot.x + slot.w and y >= slot.y and y < slot.y + slot.h then
      return true
    end
  end
  return false
end

-- First free slot; if there is none, take turns, shifted so the window below stays visible
local function pickSlot(window, monitor)
  local reserved, gap = monitor.reserved, hl.get_config("general.gaps_out").top
  local x, y = monitor.x + reserved.left + gap, monitor.y + reserved.top + gap
  local w = math.floor(monitor.width / monitor.scale) - reserved.left - reserved.right - 2 * gap
  local h = math.floor(monitor.height / monitor.scale) - reserved.top - reserved.bottom - 2 * gap
  local mainW, sideH = (w - gap) * 2 // 3, (h - gap) // 2
  local sideX, sideW = x + mainW + gap, w - mainW - gap
  local slots = {
    { x = x, y = y, w = mainW, h = h },
    { x = sideX, y = y, w = sideW, h = sideH },
    { x = sideX, y = y + sideH + gap, w = sideW, h = h - sideH - gap },
  }

  local others = {}
  for _, other in ipairs(window.workspace and hl.get_workspace_windows(window.workspace) or {}) do
    if other.address ~= window.address and other.floating and not other.hidden then
      others[#others + 1] = other
    end
  end

  for _, slot in ipairs(slots) do
    if not isTaken(slot, others) then
      return slot
    end
  end
  local slot = slots[#others % #slots + 1]
  return { x = slot.x + 30, y = slot.y + 30, w = slot.w - 30, h = slot.h - 30 }
end

local function fitOnScreen(window)
  local monitor = window and window.floating and window.monitor
  if not monitor then
    return
  end
  local slot = pickSlot(window, monitor)
  -- the title bar is drawn above the window
  local bar = util.hasTitlebar(window.class) and util.TITLEBAR or 0

  -- resize first: it keeps the centre and changes window.at
  hl.dispatch(hl.dsp.window.resize({ x = slot.w, y = slot.h - bar, window = window }))
  hl.dispatch(hl.dsp.window.move({ x = slot.x, y = slot.y + bar, window = window }))
end

-- The "desktop" tag marks windows we made float, so ones floating by a window rule (Dolphin...) aren't tiled back
local function hasTag(window, tag)
  local tags = type(window.tags) == "table" and table.concat(window.tags, " ") or (window.tags or "")
  return (" " .. tags .. " "):find(" " .. tag .. " ", 1, true) ~= nil
end

-- Floating (desktop mode): float the window and mark it as floated by us
local function floatForDesktop(window)
  if window.floating then
    return
  end
  hl.dispatch(hl.dsp.window.float({ action = "enable", window = window }))
  hl.dispatch(hl.dsp.window.tag({ tag = "+desktop", window = window }))
end

-- Tiled modes: undo floatForDesktop (does not affect default floating)
local function restoreTiled(window)
  if hasTag(window, "desktop") then
    hl.dispatch(hl.dsp.window.tag({ tag = "-desktop", window = window }))
    hl.dispatch(hl.dsp.window.float({ action = "disable", window = window }))
  end
end

-- Scrolling: the first tiled window of a workspace gets the full width
local function widenFirstColumn(window, workspace)
  if window.floating then
    return
  end

  -- colresize acts on the focused column, so the window must have focus
  local active = hl.get_active_window()
  if not active or active.address ~= window.address then
    return
  end

  for _, other in ipairs(hl.get_workspace_windows(workspace)) do
    if other.address ~= window.address and not other.floating then
      return -- not the first one: keeps column_width (0.5)
    end
  end

  hl.dispatch(hl.dsp.layout("colresize 1.0"))
end

local function adaptWindowToWorkspace(window, workspace)
  local layout = layoutOf(workspace.name)
  if layout == "floating" then
    floatForDesktop(window)
    return
  end

  restoreTiled(window)
  if layout == "scrolling" then
    widenFirstColumn(window, workspace)
  end
end

---------------------------------------------------------------- workspaces

-- The tiled layout of a workspace is set with a workspace rule
local function applyLayoutRule(workspace)
  if workspace.special then
    return
  end
  hl.workspace_rule({
    workspace = tonumber(workspace.name) and workspace.name or "name:" .. workspace.name,
    layout = layoutOf(workspace.name) == "scrolling" and "scrolling" or "dwindle",
  })
end

-- Rule and windows of a workspace after its layout changes
local function applyLayoutToWorkspace(workspace)
  if workspace.special then
    return
  end
  applyLayoutRule(workspace)
  for _, window in ipairs(hl.get_workspace_windows(workspace)) do
    adaptWindowToWorkspace(window, workspace)
  end
end

hl.on("workspace.created_early", applyLayoutRule)
for _, workspace in ipairs(hl.get_workspaces()) do -- on load
  applyLayoutRule(workspace)
end

hl.on("window.update_state", function(window, changes)
  if changes and changes.float ~= nil then
    fitOnScreen(window)
  end
end)

hl.on("window.open", function(window)
  if window.workspace then
    adaptWindowToWorkspace(window, window.workspace)
  end
end)

-- A window moving to another workspace adopts its mode (specials, i.e. minimized, are left alone)
hl.on("window.move_to_workspace", function(window, targetWorkspace)
  targetWorkspace = targetWorkspace or window.workspace
  if targetWorkspace and not targetWorkspace.special then
    adaptWindowToWorkspace(window, targetWorkspace)
  end
end)

hl.bind("SUPER + ALT + D", function()
  local workspace = hl.get_active_workspace()
  if not workspace then
    return
  end
  local layout = NEXT_LAYOUT[layoutOf(workspace.name)]
  layoutExceptions[workspace.name] = layout ~= baseLayoutOf(workspace.name) and layout or nil
  saveLayouts()
  applyLayoutToWorkspace(workspace)
end, { description = "Cycle workspace layout" })

function DesktopSetDefaultLayout(layout)
  if NEXT_LAYOUT[layout] then
    defaultLayout = layout
    writeLines(DEFAULT_LAYOUT_FILE, { layout })
    layoutExceptions = {}
    saveLayouts()
    for _, workspace in ipairs(hl.get_workspaces()) do
      applyLayoutToWorkspace(workspace)
    end
  end
  return function() end
end

---------------------------------------------------------------- raise on click
-- make the clicked window the active one
local function raiseOnClick(clickedWindow)
  if clickedWindow.fullscreen == 0 then
    if clickedWindow.floating then
      hl.dispatch(hl.dsp.window.bring_to_top()) -- the clickedWindow window is the active one
    end
    return
  end
end

hl.bind("mouse:272", function()
  local activeWindow = hl.get_active_window()
  if activeWindow then
    raiseOnClick(activeWindow)
  end
end, { non_consuming = true, transparent = true, ignore_mods = true })
