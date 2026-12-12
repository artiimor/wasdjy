import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.config
import qs.services
import qs.widgets

PopUpPanel {
  visible_name: "bright"
  implicitHeight: 60

  RowLayout {
    id: column
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.margins: 10
    spacing: 8

    Text {
      text: Bright.getIcon()
      font.family: "JetBrainsMono Nerd Font"
      color: Theme.ui.accent ?? ""
    }
  
    Slider {
      id: slider
      Layout.fillWidth: true
      implicitHeight: 14
      from: 0
      to: 1
      value: Bright.getActualBright()
      onMoved: Bright.setBrightByPercentaje(value)
  
      background: Rectangle {
        x: slider.leftPadding
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: slider.availableWidth
        height: 14
        radius: Panel.globalRadius
        color: Theme.ui.bg ?? ""
  
        Rectangle {
          width: slider.visualPosition * parent.width
          height: parent.height
          radius: Panel.globalRadius
          color: Theme.ui.accent ?? ""
        }
      }
  
      handle: Rectangle {
        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
        y: slider.topPadding + (slider.availableHeight - height) / 2
        width: 14
        height: 14
        radius: Panel.globalRadius
        color: "white" ?? ""
      }
    }

    Text {
      text: Math.round(Bright.getActualBright() * 100) + " %"
      color: Theme.ui.accent2 ?? ""
    }
  }
}
