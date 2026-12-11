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
      icon: "\u{F04AE}"
      section_color: Theme.ui.accent2 ?? ""
      visible: MprisService.playingPlayers[0]?.canGoPrevious

      TapHandler {
        onTapped: MprisService.playingPlayers[0]?.previous()
      }
    }

    BarSection {
      text: MprisService.displayName(MprisService.playingPlayers[0]) || "No track reproducing"
      section_color: Theme.ui.fg ?? ""
    }

    BarSection {
      icon: "\u{F04AD}"
      section_color: Theme.ui.accent2 ?? ""
      visible: MprisService.playingPlayers[0]?.canGoNext

      TapHandler {
        onTapped: MprisService.playingPlayers[0]?.next()
      }
    }
  }
}
