// Center: clock with the date; the calendar appears below it on hover.
import QtQuick
import Quickshell
import qs
import qs.components
import qs.services

Item {
    id: root

    implicitWidth: clockIcon.implicitWidth
    implicitHeight: Theme.barHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    BarIcon {
        id: clockIcon
        padding: 16
        pixelSize: Theme.fontSize
        color: TopBar.accent
        clickable: false
        // e.g. "jue 19  14:32" (in Spanish even if the system is in English)
        icon: "󰥔  " + clock.date.toLocaleString(Qt.locale(), "ddd d  HH:mm")

        onScrolledUp: calendar.shift(-1)
        onScrolledDown: calendar.shift(1)

        Tooltip {
            target: clockIcon
            show: clockIcon.hovered
            onVisibleChanged: if (!visible) calendar.reset()

            Calendar {
                id: calendar
                today: clock.date
            }
        }
    }
}
