import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import QtQuick.Controls
import qs.components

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

    SwitchButton {
      enabledCheck: BluetoothService.active
      changingFunction: function() { BluetoothService.onOffBluetooth() }
    }

    Repeater {
      model: BluetoothService.paired_devices

      SelectableRectangle {
        required property var modelData
        text1: modelData.connected ? "\uf0c1" : ""
        text2: modelData.name
        clickFunction: function() { BluetoothService.toggleDevice(modelData) }
      }
    }
  }
}
