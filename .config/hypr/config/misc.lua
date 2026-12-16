hl.config({
    dwindle = {
        preserve_split = true,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    misc = {
        col = {
            splash = THEME_ACCENT,
        },
        -- Flat background instead of Hyprland's default wallpaper
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = THEME_BG,
        middle_click_paste = false,
        enable_swallow = true,
        swallow_regex = "(" .. require("config.util").TERMINAL_CLASSES .. ")",
        vrr = 3,
        -- Allow relaunching the lock screen if it dies while locked
        allow_session_lock_restore = true,
    },
    render = {
        direct_scanout = 2,
        -- non_shader_cm = 0, -- if games black-screen when direct scanout toggles
    },
    xwayland = {
        force_zero_scaling = true
    },
})
