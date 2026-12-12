import QtQuick;
import QtQuick.Layouts
import qs.components
import qs.widgets
import qs.config
import qs.services.notifications

Section {
  property string message: ""
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    spacing: 12

    BarSection {
      text: Notification.message
      section_color: Theme.ui.accent2 ?? ""
    }
  }
}
