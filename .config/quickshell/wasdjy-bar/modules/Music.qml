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
    spacing: 12

    BarSection {
      icon: "\u{F04AE}"
      section_color: Theme.ui.accent2 ?? ""
      visible: MprisService.activePlayer != null && MprisService.activePlayer?.canGoPrevious

      TapHandler {
        onTapped: MprisService.activePlayer?.previous()
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }
    }

    BarSection {
      text: MprisService.activePlayer != null? MprisService.displayName(MprisService.activePlayer) : "No track reproducing"
      section_color: Theme.ui.fg ?? ""
    }

    BarSection {
      icon: MprisService.activePlayer?.isPlaying? "\u{F03E4}" : "\u{F040A}"
      section_color: Theme.ui.accent2 ?? ""
      visible: MprisService.activePlayer != null && MprisService.activePlayer?.canTogglePlaying

      TapHandler {
        onTapped: MprisService.activePlayer?.togglePlaying()
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }
    }

    BarSection {
      icon: "\u{F04AD}"
      section_color: Theme.ui.accent2 ?? ""
      visible: MprisService.activePlayer != null && MprisService.activePlayer?.canGoNext

      TapHandler {
        onTapped: MprisService.activePlayer?.next()
      }

      HoverHandler {
        cursorShape: Qt.PointingHandCursor
      }
    }
  }
}
