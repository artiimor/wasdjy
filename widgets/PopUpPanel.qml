import QtQuick
import qs.config
import qs.services

Item {
  default property alias content: background.data
  property var visible_name: ""

  implicitWidth: 300
  implicitHeight: 120
  visible: getVisibility()

  Rectangle {
    id: background
    anchors.fill: parent
    color: Theme.ui.launcherBg ?? ""
  }

  function getVisibility() {
    return Panel.activeSection === visible_name;
  }
}

