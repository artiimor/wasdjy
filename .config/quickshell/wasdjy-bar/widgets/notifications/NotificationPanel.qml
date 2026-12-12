import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components
import QtQuick.Controls
import qs.services.notifications

MultiOptionPanel {
  visible_name: "notification"
  enabledCheck: Notification.showNotifications
  changingFunction: function() { Notification.onOffShowNotifications() }
  customWidth: 500

  ListView {
    id: notificationList
    Layout.fillWidth: true
    Layout.preferredHeight: Math.min(contentHeight, 300) 
    clip: true
    spacing: 8
    model: Notification.trackedNotifications.values
    ScrollBar.vertical: ScrollBar {
      policy: ScrollBar.AsNeeded
    }

    delegate: ColumnLayout {
      id: entry
      required property var modelData
      width: ListView.view.width
      spacing: 4

      SelectableRectangle {
        text1: modelData.appName + " | "
        text2: modelData.summary
        // text3:
        clickFunction: function() {
          modelData.dismiss()
        }
      }
    }
  }
}

