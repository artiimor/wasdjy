// Welcome wizard, created only while Welcome.open (services/Welcome.qml).
// Pages: theme and mode · language and keyboard · network · basic shortcuts.
// Finish, Skip or Esc run `wasdjy-welcome done` (it doesn't show by itself again).
// Only Finish applies the chosen mode.
//
// The theme is applied at once (the wizard recolors itself: that's the preview) and
// so is the keyboard layout; the language, on the next login. The mode only at the
// end: wasdjy-config restarts qs, which would close the wizard.
// Below the launcher (Top layer, keyboard on demand): Wi-Fi… and Bluetooth… open
// their menus in it.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.components
import qs.services

PanelWindow {
    id: win

    screen: Theme.focusedScreen
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "quickshell-welcome"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    color: Qt.rgba(0, 0, 0, 0.45)

    readonly property string bin: AppLaunch.binDir
    property int page: 0
    readonly property var titles: [I18n.tr("Welcome to wasdjy"), I18n.tr("Language and keyboard"),
        I18n.tr("Network"), I18n.tr("Basic shortcuts")]

    property var themes: []   // wasdjy-theme --list
    property var modes: []    // wasdjy-config --list: { id, name, cur }
    property string mode: ""  // the chosen one, applied on finish
    property var langs: []    // wasdjy-welcome langs: { id, name, cur }
    property var layouts: []  // wasdjy-welcome layouts: { id, variant, name, cur }
    property bool langChanged: false

    // Marks the wizard as seen and closes it; then (Finish) the mode, if it changed.
    // The marker goes first: wasdjy-config restarts qs, which must not show the wizard again
    function finish(applyMode) {
        const cur = modes.find(m => m.cur)?.id;
        Quickshell.execDetached(["sh", "-c", '"$0/wasdjy-welcome" done' + (applyMode && mode && mode !== cur ? '; setsid -f "$0/wasdjy-config" "$1"' : ""),
            bin, mode]);
        Welcome.open = false;
    }

    // The clicked row becomes the current one
    function pick(list, item) {
        return list.map(i => Object.assign({}, i, { cur: i === item }));
    }

    Process {
        command: [win.bin + "/wasdjy-theme", "--list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: win.themes = AppLaunch.lines(text).map(l => JSON.parse(l))
        }
    }
    Process {
        command: [win.bin + "/wasdjy-config", "--list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                win.modes = AppLaunch.rows(text, ["id", "name", "cur"]);
                win.mode = win.modes.find(m => m.cur)?.id ?? "";
            }
        }
    }
    Process {
        command: [win.bin + "/wasdjy-welcome", "langs"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: win.langs = AppLaunch.rows(text, ["id", "name", "cur"])
        }
    }
    Process {
        command: [win.bin + "/wasdjy-welcome", "layouts"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: win.layouts = AppLaunch.rows(text, ["id", "variant", "name", "cur"])
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 680
        height: 520
        radius: Theme.radius
        color: Theme.bgSolid
        border.width: 1
        border.color: Theme.frame

        FocusScope {
            id: scope
            anchors.fill: parent
            anchors.margins: 20
            focus: true
            Component.onCompleted: forceActiveFocus()
            Keys.onEscapePressed: win.finish(false)

            ColumnLayout {
                anchors.fill: parent
                spacing: 14

                Text {
                    text: win.titles[win.page]
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: 18
                    font.bold: true
                }

                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    currentIndex: win.page

                    // ── 1. Theme and mode ──────────────────────
                    ColumnLayout {
                        spacing: 10

                        Note { text: I18n.tr("Pick a color theme and a mode. You can change them later from the system menu.") }
                        GridView {
                            id: grid
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            cellWidth: width / 4
                            cellHeight: 54
                            model: win.themes
                            delegate: Rectangle {
                                required property var modelData
                                width: grid.cellWidth - 6
                                height: grid.cellHeight - 6
                                radius: 8
                                color: modelData.bg
                                border.width: modelData.cur ? 2 : 1
                                border.color: modelData.cur ? Theme.accent : Theme.border

                                Text {
                                    x: 8
                                    y: 5
                                    width: parent.width - 16
                                    text: modelData.name
                                    elide: Text.ElideRight
                                    color: modelData.fg
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                                Row {
                                    x: 8
                                    y: parent.height - 15
                                    spacing: 4
                                    Repeater {
                                        model: modelData.colors
                                        Rectangle {
                                            required property string modelData
                                            width: 9
                                            height: 9
                                            radius: 5
                                            color: modelData
                                        }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (!modelData.cur) {
                                        Quickshell.execDetached(["setsid", "-f", win.bin + "/wasdjy-theme", modelData.dir]);
                                        win.themes = win.pick(win.themes, modelData);
                                    }
                                }
                            }
                        }
                        RowLayout {
                            spacing: 8
                            Repeater {
                                model: win.modes
                                TextButton {
                                    required property var modelData
                                    text: I18n.tr(modelData.name)
                                    primary: win.mode === modelData.id
                                    implicitHeight: 32
                                    padding: 28
                                    onClicked: win.mode = modelData.id
                                }
                            }
                            Note {
                                Layout.fillWidth: true
                                text: I18n.tr("The mode changes when you finish.")
                            }
                        }
                    }

                    // ── 2. Language and keyboard ───────────────
                    ColumnLayout {
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 16
                            ColumnLayout {
                                Layout.preferredWidth: 1
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Heading { text: I18n.tr("Language") }
                                ChoiceList {
                                    model: win.langs
                                    onPicked: item => {
                                        Quickshell.execDetached([win.bin + "/wasdjy-welcome", "lang", item.id]);
                                        win.langs = win.pick(win.langs, item);
                                        win.langChanged = true;
                                    }
                                }
                            }
                            ColumnLayout {
                                Layout.preferredWidth: 1
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Heading { text: I18n.tr("Keyboard") }
                                ChoiceList {
                                    model: win.layouts
                                    onPicked: item => {
                                        Quickshell.execDetached([win.bin + "/wasdjy-welcome", "layout", item.id, ...(item.variant ? [item.variant] : [])]);
                                        win.layouts = win.pick(win.layouts, item);
                                    }
                                }
                            }
                        }
                        Note {
                            visible: win.langChanged
                            text: I18n.tr("The language applies the next time you log in.")
                        }
                        // To try the layout
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 36
                            radius: 8
                            color: Theme.surface
                            border.width: 1
                            border.color: test.activeFocus ? Theme.accent : Theme.border

                            TextInput {
                                id: test
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg
                                font.family: Theme.font
                                font.pixelSize: 14
                                clip: true

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !test.text
                                    text: I18n.tr("Type here to try the keyboard")
                                    color: Theme.muted
                                    font: test.font
                                }
                            }
                        }
                    }

                    // ── 3. Network ─────────────────────────────
                    ColumnLayout {
                        spacing: 12
                        readonly property bool online: Net.wired !== null || Net.wifi !== null

                        Item { Layout.fillHeight: true }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: parent.online ? "󰖩" : "󰖪"
                            color: parent.online ? Theme.accent : Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 48
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: parent.online ? I18n.tr("You're connected") : I18n.tr("You're offline")
                            color: Theme.fg
                            font.family: Theme.font
                            font.pixelSize: 16
                            font.bold: true
                        }
                        Note {
                            horizontalAlignment: Text.AlignHCenter
                            text: Net.wired ? I18n.tr("Ethernet connected")
                                : Net.wifi ? Net.wifiNetwork?.name ?? ""
                                : I18n.tr("Connect to download updates and apps.")
                        }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 8
                            TextButton {
                                text: "Wi-Fi…"
                                implicitHeight: 32
                                padding: 28
                                onClicked: Net.wifiMenu()
                            }
                            TextButton {
                                text: "Bluetooth…"
                                implicitHeight: 32
                                padding: 28
                                onClicked: Net.bluetoothMenu()
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }

                    // ── 4. Basic shortcuts ─────────────────────
                    ColumnLayout {
                        spacing: 10

                        GridLayout {
                            columns: 2
                            columnSpacing: 24
                            rowSpacing: 10
                            Repeater {
                                model: [
                                    ["Super + Space", Theme.mac ? "Search" : "App launcher"],
                                    ["Super + Enter", "Terminal"],
                                    ["Super + T", "Color theme"],
                                    ["Super + Shift + T", "Config (Mac mode / Normal mode)"],
                                    ["Super + M", Theme.mac ? "Appearance" : "System menu"],
                                    ["Super + /", "Shortcut cheat sheet"],
                                    ["Super + Esc", "Power menu"]
                                ].reduce((all, [k, d]) => all.concat({ text: k, key: true }, { text: I18n.tr(d) }), [])
                                Text {
                                    required property var modelData
                                    text: modelData.text
                                    color: modelData.key ? Theme.accent : Theme.fg
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                    font.bold: !!modelData.key
                                }
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                }

                // ── Step dots and buttons ──────────────────────
                RowLayout {
                    spacing: 8

                    Repeater {
                        model: win.titles.length
                        Rectangle {
                            required property int index
                            implicitWidth: 8
                            implicitHeight: 8
                            radius: 4
                            color: index === win.page ? Theme.accent : Theme.border
                        }
                    }
                    Item { Layout.fillWidth: true }
                    TextButton {
                        visible: win.page < win.titles.length - 1
                        text: I18n.tr("Skip")
                        color: hovered ? Theme.surface : "transparent"
                        implicitHeight: 32
                        padding: 28
                        onClicked: win.finish(false)
                    }
                    TextButton {
                        visible: win.page > 0
                        text: I18n.tr("Back")
                        implicitHeight: 32
                        padding: 28
                        onClicked: win.page--
                    }
                    TextButton {
                        text: win.page < win.titles.length - 1 ? I18n.tr("Next") : I18n.tr("Finish")
                        primary: true
                        implicitHeight: 32
                        padding: 28
                        onClicked: win.page < win.titles.length - 1 ? win.page++ : win.finish(true)
                    }
                }
            }
        }
    }

    component Note: Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 12
    }
    component Heading: Text {
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
    }
    // Scrollable list of rows; the current one, highlighted
    component ChoiceList: ListView {
        id: list
        signal picked(var item)
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 2
        delegate: Rectangle {
            required property var modelData
            width: list.width
            implicitHeight: 30
            radius: 6
            color: modelData.cur ? Theme.accent : mouse.containsMouse ? Theme.surface : "transparent"

            Text {
                x: 10
                width: parent.width - 20
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.name
                elide: Text.ElideRight
                color: modelData.cur ? Theme.onAccent : Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: list.picked(modelData)
            }
        }
    }
}
