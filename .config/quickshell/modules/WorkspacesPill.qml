// While the bar is hidden (Super+B), a small pill in the top-left corner of each
// screen keeps showing its workspaces (same module as the bar: click, wheel).
// Over windows the wallpaper no longer shows, so it has its own background,
// the opposite of the text color (TopBar.fg) so it always reads.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

Variants {
    id: root

    required property bool active
    model: active && !TopBar.shown ? Quickshell.screens : []

    PanelWindow {
        id: pill
        required property ShellScreen modelData
        screen: modelData

        anchors { top: true; left: true }
        margins { top: Theme.gap; left: Theme.gap }
        exclusiveZone: -1
        WlrLayershell.namespace: "quickshell-workspaces"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        color: "transparent"
        implicitWidth: ws.implicitWidth
        implicitHeight: ws.implicitHeight

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: TopBar.solidBackground ? Theme.withAlpha(Theme.bgSolid, 0.95)
                : Theme.withAlpha(TopBar.wallpaperDark ? "#1d1d1f" : "#f5f5f7", 0.85)
        }

        Workspaces {
            id: ws
            screen: pill.modelData
        }
    }
}
