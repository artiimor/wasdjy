import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    default property alias content: holder.data

    color: Theme.ui.bg
    implicitWidth: holder.implicitWidth + 20
    implicitHeight: holder.implicitHeight + 10
    radius: height / 2

    RowLayout {
        id: holder
        anchors.centerIn: parent
        spacing: 15
    }
}
