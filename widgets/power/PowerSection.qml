import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.widgets
import qs.components

Section {
  id: root
  visible: Power.hasBattery && getVisibility()
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    BarSection {
      section_color: Power.getColor()
      icon: Power.getIcon()
      // text: Math.round(Power.powerPercentage * 100) + "%"
    }
  }
}
