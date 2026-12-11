import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root
  property string icon: ""
  property string text: ""
  property string section_color: ""

  Text {
    text: root.icon
    visible: root.icon !== ""
    color: root.section_color
    font.family: "JetBrainsMono Nerd Font"
  }

  Text {
    text: root.text
    visible: root.text !== ""
    color: root.section_color
    font.family: "JetBrainsMono Nerd Font"
  }
}
