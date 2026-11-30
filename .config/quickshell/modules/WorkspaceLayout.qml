// Layout of the active workspace of THIS screen (tiling, floating or scrolling;
// Super+Alt+D cycles it, see config/desktopmode.lua). Informative only.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs
import qs.components
import qs.services

BarIcon {
    required property ShellScreen screen
    readonly property string layout: DesktopMode.layoutOf(Hyprland.monitorFor(screen)?.activeWorkspace?.name ?? "")

    padding: 4
    icon: ({ tiling: "󰕴", floating: "󰖲", scrolling: "󰕭" })[layout]
    color: TopBar.muted
    clickable: false
}
