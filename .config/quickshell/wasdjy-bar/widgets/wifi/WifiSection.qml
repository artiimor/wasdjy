import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.widgets
import Quickshell.Networking
import qs.components

Section {
  id: root
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    BarSection {
      section_color: Theme.ui.mint
      // text: Wifi.wifi_connected_network.name
      icon: getIcon()
    }
  }

  function getIcon() {

    if (Wifi.wifi_device === undefined) {
      return "\u{f092b}"
    }
    switch (Wifi.wifi_device.state) {
      case ConnectionState.Disconnected:
        return "\u{f092b}";
      case ConnectionState.Connecting:
        return "\u{f05a9}";
      case ConnectionState.Connected:
        // TODO refactor lol
        let signalStrength = Wifi.wifi_connected_network?.signalStrength;
        if (signalStrength === 0 || signalStrength === undefined) {
          return "\u{f092f}";
        } else if (signalStrength <= 0.25) {
          return "\u{f091f}";
        } else if (signalStrength > 0.25 && 
                   signalStrength <= 0.5) {
          return "\u{f0922}";
        } else if (signalStrength > 0.5 &&
                   signalStrength <= 0.75) {
          return "\u{f0925}";
        } else {
          return "\u{f0928}";
        }
    }

    return "\u{f05a9}"
  }

  MouseArea {
    onClicked: activatePanel(wifi.visible_name)
    anchors.fill: parent
  }

  WifiPanel {
    id: wifi
  }

  function activatePanel(visible_name) {
    if (Panel.active_section == visible_name) {
      Panel.active_section = "";
    } else {
      Panel.active_section = visible_name
    }
  }
}
