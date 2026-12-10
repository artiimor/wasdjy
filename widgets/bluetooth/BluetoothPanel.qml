import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import QtQuick.Controls
import qs.components

MultiOptionPanel {
  visible_name: "bluetooth"
  enabledCheck: BluetoothService.active
  changingFunction: function() { BluetoothService.onOffBluetooth() }
  SelectableRectangle {
    text1: BluetoothService.discovering ? "Stop discovering" : "Start discovering"
    clickFunction: function() { BluetoothService.changeDiscoverState() }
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

  ListView {
    id: bluetoothList
    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(contentHeight, 300) 
    clip: true
    spacing: 8
    model: BluetoothService.discovered_devices
    ScrollBar.vertical: ScrollBar {
      policy: ScrollBar.AsNeeded
    }

    delegate: ColumnLayout {
      id: entry
      required property var modelData
      width: ListView.view.width
      spacing: 4

      SelectableRectangle {
        text1: modelData.connected? "\uf0c1" : ""
        text2: modelData.name
        clickFunction: function() {
          BluetoothService.toggleDevice(entry.modelData)
        }
      }
    }
  }
}
