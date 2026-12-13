-- Look and feel configuration

-- gaps_in, gaps_out of each wasdjy-gaps option (`wasdjy-gaps none|small|large`, saved in
-- ~/.local/state/gaps and followed by `hyprctl reload`); "small" by default
local function readGaps()
    local f = io.open(os.getenv("HOME") .. "/.local/state/gaps")
    if not f then
        return nil
    end
    local value = (f:read("*l") or ""):match("^%s*(%S+)")
    f:close()
    return value
end
local gaps = ({ none = { 0, 0 }, large = { 14, 18 } })[readGaps()] or { 8, 9 }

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
        -- Hyprland's default shadow is kept
        rounding = 4,
        rounding_power = 2,
        active_opacity = 1,
        -- Windows are always opaque (no transparency): the inactive one
        -- is told apart by darkening it a bit
        inactive_opacity = 1,
        dim_inactive = true,
        dim_strength = 0.1,
        fullscreen_opacity = 1,
        -- No compositor blur: costs GPU (and battery) every frame
        blur = { enabled = false },
    },
})
