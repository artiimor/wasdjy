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

    Item {
      id: container
      Layout.preferredWidth: 400
      Layout.fillHeight: true

      Text {
        text: MprisService.activePlayer != null? MprisService.displayName(MprisService.activePlayer) : "No track reproducing"
        color: Theme.ui.fg
        font.family: "JetBrainsMono Nerd Font"
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
      }

      RowLayout {
        // needed crap for bars
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom

        Repeater {
          model: 20

          Rectangle {
            Layout.preferredHeight: Math.min((Cava.values ? Cava.values[index] : 0) / 100 * container.height, container.height)
            width: 15

            Layout.alignment: Qt.AlignBottom // grow from the bottom
            opacity: 0.1
            z: -1
            color: Theme.ui.fg
          }
        }
      }

      // Text {
      //   text: Cava.values
      //   color: Theme.ui.fg
      //   anchors.fill: parent
      //   horizontalAlignment: Text.AlignHCenter
      //   opacity: 0.5
      //   z: -1
      // }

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
