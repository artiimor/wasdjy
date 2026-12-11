import Quickshell;
import QtQuick;
import qs.services

// TODO add shared functionality
Item {
  property var visible_name: ""
  property var controlSection: false

  visible: getVisibility()

  function getVisibility() {
    if (controlSection) {
      return Panel.panelActiveSectionIsInIdleMode();
    }
    return Panel.active_section === visible_name;
  }
}
