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

    ListView {
      id: networkList
      Layout.fillWidth: true
      Layout.preferredHeight: Math.min(contentHeight, 300) 
      clip: true
      spacing: 8
      model: Wifi.wifi_device?.networks
      ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AsNeeded   // AlwaysOn para que se vea siempre
      }

      delegate: ColumnLayout {
        id: entry
        required property var modelData
        width: ListView.view.width
        spacing: 4
        property bool showPassword: false

        SelectableRectangle {
          text1: modelData.connected? "\uf0c1" : ""
          text2: modelData.name
          text3: Wifi.getNetworkSecurityType(modelData);
          clickFunction: function() {
            if (Wifi.requirePsk(entry.modelData)) {
              entry.showPassword = !entry.showPassword
              if (entry.showPassword) {
                passwordField.forceActiveFocus()
              }
            } else {
              Wifi.connectToNetwork(entry.modelData, "")
            }
          }
        }

        TextField {
          id: passwordField
          Layout.fillWidth: true
          visible: entry.showPassword
          placeholderText: qsTr("Enter password")
          echoMode: TextInput.Password
          onAccepted: {
            Wifi.connectToNetwork(entry.modelData, text)
            entry.showPassword = false
          }
        }
      }
    }
  }
}

