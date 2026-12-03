// The bar of one screen. This is where you decide which modules go on each side.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import qs.modules
import qs.services

PanelWindow {
    id: bar

    // Variants (in shell.qml) fills this with the right screen
    required property ShellScreen modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    // The window sits against the edge so the defined background reaches the very
    // top; the old gap is now content margins
    implicitHeight: Theme.barHeight + Theme.gap
    color: "transparent"
    WlrLayershell.namespace: "quickshell-bar"

    // Background: none by default, only the icons (light or dark depending on the
    // wallpaper, see TopBar). Double-clicking an empty spot of the bar
    // "defines" it: a flat, opaque background and a thin line below. Saved in
    // TopBar (survives restarts)
    Rectangle {
        anchors.fill: parent
        color: Theme.bgSolid
        opacity: TopBar.solidBackground ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim } }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.border
        }
    }

    // Behind the content: clicks on icons, workspaces and tray go to their
    // own MouseArea; only what lands on an empty spot reaches this one
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onDoubleClicked: TopBar.toggleBackground()
    }

    Item {
        anchors.fill: parent

        Item {
            id: content
            anchors.fill: parent
            // With the background defined the edges show: center vertically
            anchors.topMargin: TopBar.solidBackground ? Theme.gap / 2 : Theme.gap
            anchors.bottomMargin: Theme.gap - anchors.topMargin
            Behavior on anchors.topMargin { NumberAnimation { duration: Theme.anim } }
            anchors.leftMargin: Theme.gap
            anchors.rightMargin: Theme.gap

            // Izquierda
            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.gap

                Workspaces { screen: bar.modelData }
                WorkspaceLayout { screen: bar.modelData }
                // Power menu (also Super+Escape; the whole system menu is on Super+M)
                BarIcon {
                    cell: Theme.iconCell
                    padding: 4
                    icon: "⏻"
                    color: TopBar.muted
                    hoverColor: Theme.red
                    tooltip: I18n.tr("Power")
                    onClicked: Launcher.toggle("power")
                }
                Media {}
            }

            // Centro
            Center {
                anchors.centerIn: parent
            }

            // Derecha
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.gap

                // Hidden while the Status drawer covers it
                Tray {
                    opacity: status.drawerOpen ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: Theme.anim } }
                }
                Status { id: status }
            }
        }
    }
}
