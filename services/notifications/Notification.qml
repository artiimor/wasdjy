pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQml
import qs.services

Singleton {
  property string test: "asd"
  property string message: "asdasd"
  property var backupPanel: ""
  NotificationServer {
    id: notifications
    onNotification: function(notification) { 
      notification.tracked = true
      message = notification.summary + " | " + notification.body
      backupPanel = Panel.activeSection

      Panel.activatePanel("singleNotification") 
      timer.start()
    }

  }

  Timer {
    id: timer
    interval: 5000; running: true; repeat: false
    onTriggered: Panel.activatePanel(backupPanel)
  }
}
