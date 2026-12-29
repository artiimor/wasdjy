-- Title bar on floating windows: the official hyprbars plugin, built by hyprpm and loaded in
-- autostart.lua. After a Hyprland upgrade rebuild it with wasdjy-update (or `hyprpm update`).
--
--   IF the app has its own header (browsers, GTK apps)  -> no bar (wasdjy-theme styles it)
--   ELSE IF the window is floating                      -> bar with the app's background color
--   ELSE (tiled)                                        -> no bar
--
--   Bar = centered title + [maximize] [close] on the right, accent color
--
--   On every new window: wait 50 ms -> tag it, so the rules above run again
--   (hyprbars creates the bar after the first pass)
--
local util = require("config.util")
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local BAR_FONT = "GeistMono Nerd Font"

-- Apps with a header of their own (colored by wasdjy-theme): no hyprbars bar
-- firefox and derivated, gtk...Sí, y queda bastante más limpio. wasdjy-theme ya genera config/theme.lua, que Hyprland carga antes que las barras, así que basta con que escriba ahí los tres colores:Sí, y queda bastante más limpio. wasdjy-theme ya genera config/theme.lua, que Hyprland carga antes que las barras, así que basta con que escriba ahí los tres colores:
local OWN_HEADER =
"^(librewolf|firefox|brave-browser|org\\.gnome\\.Nautilus|org\\.gnome\\.TextEditor|org\\.gnome\\.Calculator)$"

if hl.plugin.hyprbars then
  hl.config({
    plugin = {
      hyprbars = {
        bar_height = util.TITLEBAR,
        bar_color = THEME_WINDOW_BG,
        col = { text = TITLE_BAR },
        inactive_button_color = "rgba(00000000)",
        bar_text_font = BAR_FONT,
        bar_text_size = 11,
        bar_text_weight = "semibold",
        bar_text_align = "center",
        bar_padding = 8,
        bar_button_padding = 8,
        bar_buttons_alignment = "right",
        bar_part_of_window = true,
        bar_precedence_over_border = true,
        on_double_click = MAXIMIZE,
        icon_on_hover = false,
      },
    },
  })
  -- Added right to left
  for _, button in ipairs({
    { icon = "\u{eab8}", action = "hyprctl dispatch 'hl.dsp.window.close()'" },
    { icon = "\u{eab9}", action = MAXIMIZE },
  }) do
    hl.plugin.hyprbars.add_button({ bg_color = "rgba(00000000)", fg_color = THEME_ACCENT, size = 22, icon = button.icon, action =
    button.action })
  end

  -- Class rules, and the same again by tag: hyprbars creates the bar after the rules
  -- ran, so new windows get the tag to make them run again
  local function barRule(class, effect, value)
    hl.window_rule({ match = { class = class }, [effect] = value })
    hl.window_rule({ match = { class = class, tag = "wasdjy" }, [effect] = value })
  end
  barRule(OWN_HEADER, "hyprbars:no_bar", true)
  barRule("^(com\\.mitchellh\\.ghostty)$", "hyprbars:bar_color", THEME_TERM_BG)
  barRule("^(org\\.kde\\..*|qt6ct)$", "hyprbars:bar_color", THEME_HEADER_BG)
  barRule("^([Ss]potify)$", "hyprbars:bar_color", "rgba(000000ff)")
  barRule("^([Ss]potify)$", "hyprbars:title_color", "rgba(ffffffff)")
  hl.on("window.open", function(window)
    if window then
      hl.timer(function()
        hl.dispatch(hl.dsp.window.tag({ tag = "+wasdjy", window = window }))
      end, { timeout = 50, type = "oneshot" })
    end
  end)
  -- No bar on tiled windows
  hl.window_rule({ match = { float = false }, ["hyprbars:no_bar"] = true })
end
