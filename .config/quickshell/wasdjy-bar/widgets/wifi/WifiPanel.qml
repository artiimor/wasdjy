import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets
import qs.config
import qs.components
import QtQuick.Controls

PopUpPanel {
  visible_name: "wifi"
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
      enabledCheck: Wifi.wifi_enabled
      changingFunction: function() { Wifi.onOffWifi() }
    }

    // TODO extract
    SelectableRectangle {
      text1: Wifi.scannerEnabled ? "Stop scanner" : "Start scanner"
      clickFunction: function() { Wifi.change_scanning_state() }
    }

    Repeater {
      model: Wifi.wifi_device?.networks

      SelectableRectangle {
        required property var modelData
        text1: modelData.connected? "\uf0c1" : ""
        text2: modelData.name
        text3: Wifi.getNetworkSecurityType(modelData);
        clickFunction: function() { Wifi.connectToNetwork(modelData, "") }
      }
    }
  }
}

