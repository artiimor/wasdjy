import QtQuick
import qs.config
import qs.services
import qs.components

Text {
  // TODO remove repeated code
  property var visible_name: ""
  visible: getVisibility()

  MouseArea {
    onClicked: Panel.activatePanel("launcher")


    anchors.fill: parent
  }


  function getVisibility() {
    return Panel.active_section === visible_name;
  }

  text: Time.time
  color: Theme.ui.fg ?? ""
}
