import Quickshell
import QtQuick
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.components
import qs.widgets
import qs.widgets.audio
import qs.widgets.bluetooth
import qs.widgets.wifi
import qs.widgets.bright
import qs.widgets.power
import qs.services
import qs.modules
import qs.widgets.controllers
import qs.modules.notifications
import qs.widgets.notifications

PanelWindow {
  id: topLevel
  WlrLayershell.keyboardFocus: !Panel.panelActiveSectionIsInIdleMode()
    ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  implicitHeight: screen.height
  anchors { top: true; left: true; right: true }
  color: "transparent"
  margins.top: 10
  exclusiveZone: 30
  mask: Region {
    Region { item: workspacesPill }
    Region { item: centerPill }
  }

  Pill {
    id: workspacesPill
    anchors.top: parent.top
    anchors.leftMargin: 5
    anchors.left: parent.left
    Workspaces {}
  }

  Pill {
    id: centerPill
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter


    Launcher {
      id: launcher
      visible_name: "launcher"
    }

    Music {
      id: music
      visible_name: "music"
    }

    SingleNotificationMessage {
      id: singleNotification
      visible_name: "singleNotification"
    }

    PowerSection {
      visible_name: "shell"
    }
    BrightSection {
      visible_name: "shell"
    }
    AudioSection {
      visible_name: "shell"
    }
    Clock {
      visible_name: "shell"
    }
    BluetoothSection {
      visible_name: "shell"
    }
    WifiSection {
      visible_name: "shell"
    }
    NotificationSection{
      visible_name: "shell"
    }

    AudioPanel {
      id: audio_panel
      visible_name: "audio"
    }
    BluetoothPanel {
      id: bluetooth_panel
      visible_name: "bluetooth"
    }
    WifiPanel {
      id: wifi_panel
      visible_name: "wifi"
    }
    BrightPanel {
      id: bright_panel
      visible_name: "bright"
    }
    NotificationPanel{
      id: notification_panel
      visible_name: "notification"
    }

    AvController {
      id: avController
      controlSection: true
    }
  }

  HyprlandFocusGrab {
    id: grab
    active: !Panel.panelActiveSectionIsInIdleMode()
    windows: [ topLevel ]
    onCleared: Panel.activeSection = Panel.activeMode
  }
}
