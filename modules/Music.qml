import Quickshell;
import QtQuick;
import QtQuick.Layouts
import qs.components
import qs.widgets
import qs.services
import qs.config

Section {
  id: root
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  RowLayout {
    id: row
    BarSection {
      text: MprisService.playingPlayers[0].trackTitle
      section_color: Theme.ui.fg ?? ""

      // icon: getIcon()
    }
  }
}
