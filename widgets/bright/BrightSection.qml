import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.widgets
import qs.components

Section {
  id: root
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    BarSection {
      section_color: "#FCEB6A"
      icon: Bright.getIcon()
      // text: Math.round(Bright.getActualBright() * 100) + "%"
    }
  }

  MouseArea {
    onClicked: Panel.activatePanel(bright_panel.visible_name)
    anchors.fill: parent
  }

  BrightPanel {
    id: bright_panel
  }
}
