import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.widgets
import Quickshell.Networking
import qs.components
import qs.services.notifications

Section {
  id: root
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    BarSection {
      section_color: Theme.ui.fg
      icon: "\uf0f3"
    }
  }

  MouseArea {
    onClicked: function() {
      activatePanel(notification.visible_name)
      console.log("pito")
      console.log(Notification.trackedNotifications.values)
    }
    anchors.fill: parent
  }

  NotificationPanel {
    id: notification
  }

  function activatePanel(visible_name) {
    if (Panel.activeSection == visible_name) {
      Panel.activeSection = "";
    } else {
      Panel.activeSection = visible_name
    }
  }
}
