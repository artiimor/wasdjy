-- Title bar on floating windows: the official hyprbars plugin, built by hyprpm and loaded in
-- autostart.lua. After a Hyprland upgrade rebuild it with wasdjy-update (or `hyprpm update`).
local util = require("config.util")
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local CLOSE = [[hyprctl dispatch 'hl.dsp.window.close()']]
local BAR_FONT = "JetBrainsMono Nerd Font Propo" -- also draws the button glyphs (Nerd Font)

if hl.plugin.hyprbars then
	local BAR_TEXT = THEME_FG or "rgba(d9d6e6ff)"
	hl.config({
		plugin = {
			hyprbars = {
				bar_height = util.TITLEBAR,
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
	-- Added right to left
	for _, button in ipairs({ { "󰅖", CLOSE }, { "󰝣", MAXIMIZE } }) do
		hl.plugin.hyprbars.add_button({ bg_color = "rgba(00000000)", fg_color = BAR_TEXT, size = 24, icon = button[1], action = button[2] })
	end
	-- No bar on tiled windows
	hl.window_rule({ match = { float = false }, ["hyprbars:no_bar"] = true })
end
