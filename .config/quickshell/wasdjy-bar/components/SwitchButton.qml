import QtQuick
import QtQuick.Controls
import qs.config
import qs.services

Switch {
  required property bool enabledCheck;
  required property var changingFunction;

  id: sw
  text: qsTr("On/Off")
  checked: enabledCheck
  onClicked: changingFunction()
  contentItem: Text {
    text: sw.text
    color: Theme.ui.fg
    leftPadding: sw.indicator.width + 8
    verticalAlignment: Text.AlignVCenter
  }

  indicator: Rectangle {
    implicitWidth: 38; implicitHeight: 22; radius: 11
    color: sw.checked ? Theme.ui.accent : Theme.ui.surface
    border.color: Theme.ui.border
    Behavior on color { ColorAnimation { duration: 120 } }
    Rectangle {
      width: 18; height: 18; radius: 9; y: 2
      x: sw.checked ? parent.width - width - 2 : 2
      color: Theme.ui.fg
      Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
  }
}

