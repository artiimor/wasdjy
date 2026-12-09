import Quickshell;
import QtQuick;
import qs.services

// TODO add shared functionality
Item {
  property var visible_name: ""

  visible: getVisibility()

  function getVisibility() {
    return Panel.active_section === visible_name;
  }
}
