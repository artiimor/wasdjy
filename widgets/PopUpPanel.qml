import QtQuick
import qs.config
import qs.services

Item {
  default property alias content: background.data
  property var visible_name: ""
  property int customWidth: 300

  implicitWidth: customWidth
  implicitHeight: 120
  visible: getVisibility()

  Rectangle {
    id: background
    anchors.fill: parent
    color: Theme.ui.launcherBg ?? ""
    radius: Panel.globalRadius
  }

  function getVisibility() {
    return Panel.activeSection === visible_name;
  }
}

