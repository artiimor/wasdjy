import Quickshell;
import QtQuick;
import QtQuick.Layouts
import QtQuick.Controls
import qs.widgets

PopUpPanel {
  id: root
  required property var enabledCheck;
  required property var changingFunction;
  default property alias content: column.data

  implicitHeight: column.implicitHeight + 32

  ColumnLayout {
    id: column
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 10
    anchors.topMargin: 16
    spacing: 8

    SwitchButton {
      enabledCheck: root.enabledCheck
      changingFunction: root.changingFunction
    }
  }
}

