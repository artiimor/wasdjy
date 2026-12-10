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
      section_color: Theme.ui.fg ?? ""
      icon: Audio.getIcon()
      // text: Math.round(Audio.volume * 100) + "%"
    }
  }
  
  MouseArea {
    onClicked: Panel.activatePanel("audio")
    anchors.fill: parent
  }

}
