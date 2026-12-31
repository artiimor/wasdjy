hl.workspace_rule({ workspace = "name:gaming", monitor = PRIMARY_MONITOR, default = true })

local function fixWorkspaces()
    hl.timer(function()
        local focused = hl.get_active_monitor()
        for _, monitor in ipairs(hl.get_monitors()) do
            local ws, base = monitor.active_workspace, monitor.id * 10
            if ws and ws.windows == 0 and (ws.id <= base or ws.id > base + 10) then
                hl.dispatch(hl.dsp.focus({ monitor = monitor.name }))
                hl.dispatch(hl.dsp.focus({ workspace = base + 1, on_current_monitor = true }))
            end
        end
        if focused then
            hl.dispatch(hl.dsp.focus({ monitor = focused.name }))
        end
    end, { timeout = 500, type = "oneshot" })
end

hl.on("hyprland.start", fixWorkspaces)
hl.on("monitor.added", fixWorkspaces)
