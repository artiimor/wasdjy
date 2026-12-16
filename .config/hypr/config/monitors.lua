-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Output names: `hyprctl monitors all`; install.sh writes one rule per detected screen.
-- Example for a specific screen (wins over the general rule):
-- hl.monitor({
--     output    = "eDP-1",
--     mode      = "1920x1080@60",
--     position  = "0x0",
--     scale     = "1",
-- })

-- General rule (output "" = any screen)
hl.monitor({
    output    = "",
    mode      = "preferred",
    position  = "auto",
    scale     = "auto",
})
