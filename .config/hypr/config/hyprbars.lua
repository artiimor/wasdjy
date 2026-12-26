-- Title bar on floating windows: the official hyprbars plugin, built by hyprpm and loaded in
-- autostart.lua. After a Hyprland upgrade rebuild it with wasdjy-update (or `hyprpm update`).
local util = require("config.util")
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local BAR_FONT = "GeistMono Nerd Font"

if hl.plugin.hyprbars then
  local BAR_TEXT = THEME_FG or "rgba(d9d6e6ff)"
  hl.config({
    plugin = {
      hyprbars = {
        bar_height = util.TITLEBAR,
        bar_color = THEME_BG,
        col = { text = TITLE_BAR },
        bar_text_font = BAR_FONT,
        bar_text_size = 11,
        bar_text_weight = "semibold",
        bar_padding = 11,
        bar_button_padding = 14,
        bar_buttons_alignment = "right",
        bar_part_of_window = true,
        bar_precedence_over_border = true,
        on_double_click = MAXIMIZE,
        icon_on_hover = false,
      },
    },
  })
  -- Added right to left
  hl.plugin.hyprbars.add_button({
    bg_color = "rgba(00000000)", 
    fg_color = THEME_ACCENT,
    size = 26,
    icon = "\u{eab8}",
    action = "hyprctl dispatch 'hl.dsp.window.close()'",
  })
  hl.plugin.hyprbars.add_button({
    bg_color = "rgba(00000000)", 
    fg_color = THEME_ACCENT,
    size = 26,
    icon = "\u{eab9}",
    action = MAXIMIZE,
  })
  -- No bar on tiled windows
  hl.window_rule({ match = { float = false }, ["hyprbars:no_bar"] = true })
end
