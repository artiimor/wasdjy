-- Look and feel

hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    extend_border_grab_area = 10,
    resize_on_border = true,
    col = {
      active_border = {
        colors = THEME_BORDER,
        angle = 45,
      },
      inactive_border = THEME_INACTIVE,
    },
  },
  group = {
    col = {
      border_active = THEME_GROUP,
      border_inactive = THEME_INACTIVE,
      border_locked_active = THEME_ACCENT,
      border_locked_inactive = THEME_INACTIVE,
    },
    groupbar = {
      col = {
        active = THEME_GROUP,
        inactive = THEME_INACTIVE,
        locked_active = THEME_ACCENT,
        locked_inactive = THEME_INACTIVE,
      },
    },
  },
  decoration = {
    dim_special = 0.3,
    rounding = THEME_ROUNDING or 0,
    rounding_power = 2,
    active_opacity = 1,
    -- Opaque windows; the inactive one is dimmed instead
    inactive_opacity = 1,
    dim_inactive = false,
    dim_strength = 0.1,
    fullscreen_opacity = 1,
    -- No blur: costs GPU and battery
    blur = { enabled = false },
    shadow = { enabled = true, range = 30, render_power = 3, color = "rgba(00000073)", color_inactive = "rgba(00000000)", offset = { 0, 5 } },
  },
})
