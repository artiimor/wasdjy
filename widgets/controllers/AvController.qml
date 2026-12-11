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
      section_color: Theme.ui.fg
      icon: "\u{F04E1}"
    }
  }

  MouseArea {
    onClicked: function() { 
      Panel.nextActiveMode();
      Panel.activatePanel(Panel.activeMode);
    }

    anchors.fill: parent
  }
}
