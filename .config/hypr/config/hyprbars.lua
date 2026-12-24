-- Title bar on floating windows: the official hyprbars plugin, built by hyprpm and loaded in
-- autostart.lua. After a Hyprland upgrade rebuild it with wasdjy-update (or `hyprpm update`).
local util = require("config.util")
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local BAR_FONT = "Monaco" -- also draws the button glyphs (Nerd Font)

if hl.plugin.hyprbars then
  local BAR_TEXT = THEME_FG or "rgba(d9d6e6ff)"
  hl.config({
    plugin = {
      hyprbars = {
        bar_height = util.TITLEBAR,
        bar_color = THEME_TITLEBAR or THEME_BG,
        col = { text = TITLE_BAR },
        bar_text_font = BAR_FONT,
        bar_text_size = 13,
        bar_padding = 10,
        bar_button_padding = 8,
        bar_buttons_alignment = "left",
        inactive_button_color = "rgba(ffffff22)",
        bar_part_of_window = true,
        bar_precedence_over_border = true,
        on_double_click = MAXIMIZE,
        icon_on_hover = true,
      },
    },
  })
  -- Added right to left
  hl.plugin.hyprbars.add_button({
    bg_color = "rgb(797979)",
    fg_color = "rgb(000000)",
    size = 15,
    icon = "X",
    action = "hyprctl dispatch 'hl.dsp.window.close()'",
  })
  hl.plugin.hyprbars.add_button({
    bg_color = "rgb(797979)",
    fg_color = "rgb(000000)",
    size = 15,
    icon = "-",
    action = MAXIMIZE,
  })
  -- No bar on tiled windows
  hl.window_rule({ match = { float = false }, ["hyprbars:no_bar"] = true })
end
