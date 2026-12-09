import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config

Row {
  id: root
  spacing: 10
  readonly property HyprlandMonitor monitor: Hyprland.monitorFor(QsWindow.window?.screen)

  Repeater {
    model: Hyprland.workspaces.values.filter(w => w.monitor === root.monitor)
    Text {
      required property HyprlandWorkspace modelData
      text: modelData.id % 10
      color: modelData.focused ?  Theme.ui.accent : Theme.ui.fg
      MouseArea {
        onClicked: modelData.activate()
        anchors.fill: parent
      }
    }
  }
}

