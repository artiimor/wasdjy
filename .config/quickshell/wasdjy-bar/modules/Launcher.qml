import Quickshell;
import QtQuick;
import QtQuick.Layouts;
import QtQuick.Controls
import qs.components;
import qs.widgets
import qs.services.launcher
import qs.services


PopUpPanel {
  id: root
  implicitHeight: 400

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 16
    spacing: 8
    onVisibleChanged: if (visible) searchField.forceActiveFocus()
    function closeLauncher(){
        currentIndex: 0
        searchField.text = ""
        Panel.activatePanel("shell")
    }

    Keys.onPressed: (event) => {
      // this one for debug
      // if (event.key == Qt.Key_Left) {
      //   console.log("move left");
      //   console.log(appList.currentItem.modelData.name);
      //   event.accepted = true;
      // }

      if (event.key == Qt.Key_Up) {
        console.log(appList.count)
        appList.currentIndex = Math.max(0, appList.currentIndex - 1)
        event.accepted = true;
      }
      if (event.key == Qt.Key_Down) {
        appList.currentIndex = Math.min(appList.count - 1, appList.currentIndex + 1)
        event.accepted = true;
      }
      if (event.key == Qt.Key_Return) {
        Desktop.runApp(appList.currentItem.modelData)
        closeLauncher()
      }
      if (event.key == Qt.Key_Escape) {
        closeLauncher()
      }
    }

    TextField {
      id: searchField
      Layout.fillWidth: true
      placeholderText: qsTr("search...")
      onTextChanged: Desktop.filter = text
    }

    ListView {
      id: appList
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      spacing: 8
      model: Desktop.apps
      currentIndex: 0
      highlightFollowsCurrentItem: true
      focus: true
      ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AsNeeded
      }

      delegate: ColumnLayout {
        id: entry
        required property int index
        required property var modelData
        width: ListView.view.width
        spacing: 4

        SelectableRectangle {
          text1: ""
          text2: modelData.name
          selected: entry.ListView.isCurrentItem
          clickFunction: function() { Desktop.runApp(modelData)
          closeLauncher()
        }
          hoverFunction: function() { appList.currentIndex = entry.index }
        }
      }
    }
  }
}
