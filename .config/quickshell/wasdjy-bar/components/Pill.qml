import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services

Rectangle {
  default property alias content: holder.data
  // animation
  clip: true
  Behavior on implicitWidth {
    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
  }
  Behavior on implicitHeight {
    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
  }
  Behavior on radius {
    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
  }

  color: Theme.ui.bg
  implicitWidth: holder.implicitWidth + 20
  implicitHeight: holder.implicitHeight + 10
  radius: Math.min(height / 2, 15)

  RowLayout {
    id: holder
    anchors.centerIn: parent
    spacing: 15
  }
}
