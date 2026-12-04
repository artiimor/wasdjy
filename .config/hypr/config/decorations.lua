-- Look and feel configuration

-- gaps_in, gaps_out of each wasdjy-gaps option (GAPS, see profile.lua); "small" by default
local gaps = ({ none = { 0, 0 }, large = { 14, 18 } })[GAPS] or { 8, 9 }

hl.config({
    general = {
        gaps_in = gaps[1],
        gaps_out = gaps[2],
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
        -- Both profiles ("default" keeps Hyprland's default shadow)
        rounding = 4,
        rounding_power = 2,
        active_opacity = 1,
        -- Windows are always opaque (no transparency): in "default" the inactive one
        -- is told apart by darkening it a bit
        inactive_opacity = 1,
        dim_inactive = true,
        dim_strength = 0.1,
        fullscreen_opacity = 1,
        -- No compositor blur in any profile: costs GPU (and battery) every frame
        blur = { enabled = false },
    },
})

-- "mac" profile: shadow turned off
if PROFILE_MAC then
    hl.config({
        decoration = {
            dim_inactive = false,
            shadow = {
                enabled = false,
                range = 24,
                render_power = 3,
                offset = "0 6",
                color = PROFILE_LIGHT and "rgba(00000040)" or "rgba(00000077)",
                color_inactive = PROFILE_LIGHT and "rgba(00000022)" or "rgba(00000044)",
            },
        },
    })
end

-- Increase contrast (CONTRAST, see profile.lua and wasdjy-contrast): the active
-- border in the theme's text color and the inactive one too, at 60 %, so
-- window outlines are always visible (the theme's inactive grey gets lost
-- on light backgrounds). With CONTRAST_UI only floating windows get them
if CONTRAST then
    local inactive = THEME_FG:gsub("%x%x%)$", "99)")
    if CONTRAST_UI then
        hl.window_rule({ match = { float = true }, border_color = THEME_FG .. " " .. inactive })
    else
        hl.config({
            general = {
                col = {
                    active_border = THEME_FG,
                    inactive_border = inactive,
                },
            },
        })
    end
end
