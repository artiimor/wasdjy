import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets

PopUpPanel {
  visible_name: "bluetooth"
  implicitHeight: column.implicitHeight + 32

  ColumnLayout {
    id: column
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 10
    anchors.topMargin: 16
    spacing: 8

    Repeater {
      model: BluetoothService.paired_devices

      Rectangle {
        required property var modelData
        Layout.fillWidth: true
        implicitHeight: row.implicitHeight + 21

        color: mouse.hovered? Theme.ui.surface : Theme.ui.launcherBg

        HoverHandler {
          id: mouse
          acceptedDevices: PointerDevice.mouse | PointerDevice.TouchPad
        }

        RowLayout {
          id: row
          anchors.fill: parent
          anchors.leftMargin: 10
          anchors.rightMargin: 10
          spacing: 8

          IconImage {
            implicitSize: 16
            source: Quickshell.iconPath(modelData.icon, "bluetooth")
          }

          Text {
            Layout.fillWidth: true
            text: modelData.name
            color: Theme.ui.fg
          }

          Rectangle {
            implicitWidth: 22
            implicitHeight: 22
            radius: 11
            color: closeHover.hovered ? getColor() : "transparent"

            Text {
              anchors.centerIn: parent
              text: "\u{f06a5}"
              color: closeHover.hovered ? getColor() : Theme.ui.fg
              font.family: "JetBrainsMono Nerd Font"
            }

            HoverHandler {
              id: closeHover
              cursorShape: Qt.PointingHandCursor
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: BluetoothService.toggleDevice(modelData)
            }

            function getColor() {
              if (modelData.connected) {
                return Theme.ui.red;
              } else {
                return Theme.ui.mint;
              }
            }
          }
        }
      }
    }
  }
}

