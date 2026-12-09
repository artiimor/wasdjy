import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
  required property string text1;
  property string text2;
  property string text3;

  required property var clickFunction;

  Layout.fillWidth: true
  implicitHeight: row.implicitHeight + 21

  color: mouse.hovered? Theme.ui.surface : Theme.ui.launcherBg

  HoverHandler {
    id: mouse
    acceptedDevices: PointerDevice.mouse | PointerDevice.TouchPad
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: clickFunction();
  }

  RowLayout {
    id: row
    anchors.fill: parent
    anchors.leftMargin: 10
    anchors.rightMargin: 10
    spacing: 8

    Text {
      text: text1 ?? ""
      color: Theme.ui.fg ?? ""
    }

    Text {
      Layout.fillWidth: true
      text: text2 ?? ""
      color: Theme.ui.fg
    }

    Text {
      Layout.fillWidth: true
      text: text3 ?? ""
      color: Theme.ui.fg
    }

  }
}

