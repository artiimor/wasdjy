pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQml
import qs.services

Singleton {
  property string message: ""
  property var backupPanel: ""
  property var server: notifications
  property var trackedNotifications: notifications.trackedNotifications
  property var showNotifications: true

  NotificationServer {
    id: notifications
    onNotification: function(notification) { 
      notification.tracked = true
      if (!showNotifications) return;
      message = notification.summary + " | " + notification.body
      backupPanel = Panel.activeSection

      Panel.activatePanel("singleNotification") 
      timer.start()
    }
  }

  Timer {
    id: timer
    interval: 5000; running: false; repeat: false
    onTriggered: Panel.activatePanel(backupPanel)
  }

  function onOffShowNotifications() {
    showNotifications = !showNotifications
  }
}
