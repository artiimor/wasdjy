import Quickshell
import QtQuick
import qs.config
import qs.services

PopupWindow {
  default property alias content: background.data
  property var visible_name: ""

  color: "transparent"
  anchor.margins.bottom: -15
  anchor.edges: Edges.Bottom
  anchor.gravity: Edges.Bottom
  implicitWidth: 300
  implicitHeight: 120
  visible: getVisibility()

  Rectangle {
    id: background
    anchors.fill: parent
    color: Theme.ui.launcherBg ?? ""
    border.color: Theme.ui.fg ?? ""
    border.width: 1
    radius: 5
  }

  function getVisibility() {
    return Panel.active_section === visible_name;
  }
}

