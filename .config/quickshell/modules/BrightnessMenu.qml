// Brightness slider and night light (click the brightness icon in the bar), like
// the volume mixer. Closed by clicking outside. Without a backlit panel only the
// night light shows.
import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

BarPopup {
    id: root

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 24

    Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 2

        Text {
            visible: Brightness.available
            text: I18n.tr("Brightness")
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 12
            font.bold: true
        }
        SliderRow {
            visible: Brightness.available
            width: parent.width
            icon: Brightness.icon
            iconColor: Theme.yellow
            value: Brightness.percent / 100
            onMoved: v => Brightness.set(v * 100)
        }

        // Night light · Button: on/off · Wheel on the row: temperature
        Item {
            width: parent.width
            implicitHeight: night.implicitHeight + (Brightness.available ? 8 : 0)

            RowLayout {
                id: night
                anchors.bottom: parent.bottom
                width: parent.width
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    text: NightLight.icon + "  " + (NightLight.state === "on" ? I18n.tr("Night light: %1 K", NightLight.temperature)
                        : NightLight.state === "off" ? I18n.tr("Night light off")
                        : I18n.tr("hyprsunset is not running"))
                    elide: Text.ElideRight
                    color: NightLight.state === "on" ? Theme.yellow : Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.bold: true
                }
                TextButton {
                    visible: NightLight.state !== "unavailable"
                    text: NightLight.state === "on" ? I18n.tr("Turn off") : I18n.tr("Turn on")
                    onClicked: NightLight.toggle()
                }
            }

            WheelHandler {
                enabled: NightLight.state === "on"
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: w => w.angleDelta.y > 0 ? NightLight.cooler() : NightLight.warmer()
            }
        }
    }
}
