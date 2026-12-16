-- Input

hl.config({
    input = {
        kb_layout = "us",
        kb_options = "caps:none",
        kb_variant = "altgr-intl", -- AltGr + a/e/i/o/u = áéíóú, AltGr + n = ñ
        -- sensitivity = -0.25,
        accel_profile = "flat",
    },
    -- Software cursors, if needed:
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

-- ThinkPad Alt/Super swap and CapsLock->Control are done by keyd (/etc/keyd/thinkpad.conf), not xkb

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
