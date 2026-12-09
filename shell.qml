import Quickshell
import qs.components
import qs.widgets
import qs.widgets.audio
import qs.widgets.bluetooth
import qs.widgets.wifi
import qs.widgets.bright
import qs.widgets.power

PanelWindow {
  id: toplevel

  anchors { top: true; left: true; right: true }
  implicitHeight: 30
  color: "transparent"
  margins.top: 10

  Pill {
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.leftMargin: 5
    anchors.left: parent.left
    Workspaces {}
  }

  Pill {
    anchors.centerIn: parent

    PowerSection {}
    BrightSection {}
    AudioSection {}
    Clock {}
    BluetoothSection {}
    WifiSection {}
  }

  // Workspaces {
  //   anchors.left: parent.left
  //   anchors.verticalCenter: parent.verticalCenter
  //   anchors.leftMargin: 20
  // }
}
