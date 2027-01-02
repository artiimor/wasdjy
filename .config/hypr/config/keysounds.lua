-- Keyboard sounds played by Hyprland itself: nothing else has to read the keyboard.
-- SUPER + ALT + S: sounds on / off. SUPER + ALT + N: next switch.
-- To disable for good: remove require("config.keysounds") from hyprland.lua.
--
-- Credits:
--   Sounds: kbsim by Thomas Lai, MIT (https://github.com/tplai/kbsim)
--   Idea: keyboardsounds by Nathan Fiscaletti (https://github.com/nathan-fiscaletti/keyboardsounds)

local SWITCHES = {
	"alpaca", "blackink", "bluealps", "boxnavy", "buckling", "cream", "holypanda",
	"mxblack", "mxblue", "mxbrown", "redink", "topre", "turquoise",
}
-- SUPER + ALT + N rewrites this line, keep it as `local switch = "name"`
local switch = "topre"

local SOUNDS_DIR = os.getenv("HOME") .. "/.local/share/keysounds/" .. switch .. "/"
local THIS_FILE = "~/.config/hypr/config/keysounds.lua"
local NOTIFY = "notify-send 'Sonido del teclado' "

-- Hyprland keycode = evdev code + 8
local KEYCODE_RANGES = { { 9, 96 }, { 104, 119 }, { 133, 135 } }
local SPECIAL_KEYS = {
	[22] = "back", [119] = "back", -- Backspace, Delete
	[36] = "enter", [104] = "enter", -- Enter, keypad Enter
	[65] = "space",
}
local REPEATING_KEYS = { [22] = true, [119] = true } -- one sound per deleted character
local GENERIC_PRESS_VARIANTS = 5

local sound_binds = {}

local function bind_sound(code, sound, options)
	local command = "pw-play --latency=20ms " .. SOUNDS_DIR .. sound .. ".wav"
	options.non_consuming = true
	options.ignore_mods = true
	table.insert(sound_binds, hl.bind("code:" .. code, hl.dsp.exec_cmd(command), options))
end

local function bind_key(code, variant)
	local special = SPECIAL_KEYS[code]
	local press_sound = "press_" .. (special or ("key" .. variant))
	local release_sound = "release_" .. (special or "key")

	bind_sound(code, press_sound, { repeating = REPEATING_KEYS[code] or false })
	bind_sound(code, release_sound, { release = true })
end

local function bind_all_keys()
	local key_count = 0
	for _, range in ipairs(KEYCODE_RANGES) do
		for code = range[1], range[2] do
			-- Neighbouring keys get different press sounds
			bind_key(code, key_count % GENERIC_PRESS_VARIANTS + 1)
			key_count = key_count + 1
		end
	end
end

local function next_switch()
	for i, name in ipairs(SWITCHES) do
		if name == switch then
			return SWITCHES[i % #SWITCHES + 1]
		end
	end
	return SWITCHES[1]
end

-- Sounds are back on after a reload or restart
local enabled = true
local function toggle_sounds()
	enabled = not enabled
	for _, bind in ipairs(sound_binds) do
		bind:set_enabled(enabled)
	end
	hl.exec_cmd(NOTIFY .. (enabled and "Activado" or "Apagado"))
end

local function change_switch_command()
	local name = next_switch()
	local rewrite = string.format([[sed -i --follow-symlinks 's/^local switch = .*/local switch = "%s"/' %s]],
		name, THIS_FILE)
	return rewrite .. " && hyprctl reload && " .. NOTIFY .. name
end

bind_all_keys()
hl.bind("SUPER + ALT + S", toggle_sounds, { description = "Keyboard sounds on / off" })
hl.bind("SUPER + ALT + N", hl.dsp.exec_cmd(change_switch_command()), { description = "Next keyboard switch sound" })
