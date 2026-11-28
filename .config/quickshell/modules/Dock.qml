// Desktop-mode dock (config/desktopmode.lua in Hyprland), like macOS's. It only
// shows on screens whose active workspace is in desktop mode.
// Pinned apps, then the running ones not pinned (one icon per app, a dot below
// if it has windows on this workspace), a separator and the minimized windows (dimmer).
//   click on a pinned app without windows   launches it
//   click on an app                         brings its window to the front; on the
//                                           active one minimizes it; with several, cycles
//   click on a minimized one                restores it on this workspace
//   right click                             Keep in Dock / Remove from Dock
// Pinned apps: desktop entry ids, one per line, in ~/.local/state/dock-apps.
// Icons near the mouse grow (magnification), only computed while hovered.
// Auto-hides (Theme.dockAutohide): appears when the mouse rests a moment on the
// bottom edge. Otherwise always shown, reserving its space.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.components
import qs.services

Variants {
    id: root

    model: Quickshell.screens

    PanelWindow {
        id: dock

        required property ShellScreen modelData
        readonly property HyprlandWorkspace workspace: Hyprland.monitorFor(modelData)?.activeWorkspace ?? null
        readonly property var windows: Hyprland.toplevels.values.filter(t =>
            t.workspace && (t.workspace.id === workspace?.id || t.workspace.name === "special:minimized"))

        // Sizes: icon, space between icons, separator, padding of the box (the sides
        // also get half a cellGap from the edge icons)
        readonly property int iconSize: 48
        readonly property int cellGap: 8
        readonly property int sepWidth: 17
        readonly property int padX: 6
        readonly property int padTop: 10
        readonly property int padBottom: 13   // room for the dot
        readonly property int boxHeight: padTop + iconSize + padBottom
        // Magnification: the icon under the mouse grows up to maxScale; the effect
        // fades out at `reach` pixels from the mouse
        readonly property real maxScale: 1.5
        readonly property real reach: iconSize * 3
        readonly property int grow: Math.ceil(iconSize * (maxScale - 1))
        // The row grows by about reach * (maxScale - 1) in all, maybe all to one side
        readonly property int spread: Math.ceil(reach * (maxScale - 1))

        screen: modelData
        visible: workspace !== null && DesktopMode.workspaces.includes(workspace.name)
        anchors.bottom: true
        // Extra margin around the dock: while visible, the mouse can stray a bit without hiding it.
        // The width is the unmagnified one plus room for the magnification on each
        // side: the window doesn't resize while the mouse moves
        readonly property int slack: 40
        implicitWidth: Math.max(layout.width + padX * 2, 64) + Theme.gap * 2 + slack * 2 + spread * 2
        implicitHeight: boxHeight + Theme.gap * 2 + Math.max(slack, grow)
        color: "transparent"
        WlrLayershell.namespace: "quickshell-dock"
        // Auto-hiding it reserves no space (windows use the whole screen); always
        // shown it reserves its height (-1 = layer-shell "ignore")
        exclusiveZone: Theme.dockAutohide ? -1 : boxHeight + Theme.gap
        // Hidden it only captures the edge strip; the rest lets the mouse through.
        // Always shown, only the dock (without the slack, which would cover windows)
        mask: Region { item: !Theme.dockAutohide ? zone : dock.shown ? area : edge }

        property bool revealed: false
        readonly property bool shown: revealed || !Theme.dockAutohide

        Timer {
            interval: 250
            running: areaHover.hovered && !dock.revealed
            onTriggered: dock.revealed = true
        }

        Timer {
            interval: 400
            running: dock.revealed && !areaHover.hovered && !menu.visible
            onTriggered: dock.revealed = false
        }

        // ── Pinned apps ──
        FileView {
            id: pinFile
            path: Quickshell.env("HOME") + "/.local/state/dock-apps"
            blockLoading: true
            printErrors: false
            watchChanges: true
            onFileChanged: reload()
        }
        // Without the file: ghostty, dolphin and firefox (those installed)
        readonly property var pinned: pinFile.loaded
            ? pinFile.text().split("\n").map(s => s.trim()).filter(s => s !== "")
            : ["ghostty", "dolphin", "firefox"].map(a => DesktopEntries.heuristicLookup(a)?.id).filter(id => !!id)
        function togglePin(id) {
            const list = pinned.includes(id) ? pinned.filter(p => p !== id) : [...pinned, id];
            pinFile.setText(list.map(p => p + "\n").join(""));
        }

        // ── Dock items ──
        // { kind: "app" | "sep" | "min", entry, appId, wins, w0, x0 }; w0 and x0 are the
        // width and center of the item in the unmagnified row (magnification is computed from it,
        // so growing doesn't move what it's computed from)
        function appIdOf(t) { return t.wayland?.appId ?? t.lastIpcObject?.class ?? ""; }
        readonly property var layout: {
            DesktopEntries.applications.values; // recompute when the entries load
            const apps = [];
            for (const id of pinned) {
                const e = DesktopEntries.byId(id);
                if (e)
                    apps.push({ kind: "app", entry: e, appId: id, wins: [] });
            }
            const mins = [];
            for (const t of windows) {
                const appId = appIdOf(t);
                const e = DesktopEntries.heuristicLookup(appId);
                if (t.workspace.name === "special:minimized") {
                    mins.push({ kind: "min", entry: e, appId: appId, wins: [t] });
                    continue;
                }
                let a = apps.find(x => e ? x.entry?.id === e.id : x.appId === appId);
                if (!a) {
                    a = { kind: "app", entry: e, appId: appId, wins: [] };
                    apps.push(a);
                }
                a.wins.push(t);
            }
            const list = apps.length && mins.length ? [...apps, { kind: "sep" }, ...mins] : [...apps, ...mins];
            let x = 0;
            for (const it of list) {
                it.w0 = it.kind === "sep" ? sepWidth : iconSize + cellGap;
                it.x0 = x + it.w0 / 2;
                x += it.w0;
            }
            return { list: list, width: x };
        }

        // Magnification: mag goes 0 → 1 when the mouse enters the zone (animated).
        // areaHover keeps hover over the buttons; the point only changes on pointer events
        readonly property bool overDock: {
            const p = areaHover.point.position;
            return areaHover.hovered && p.x >= zone.x && p.x < zone.x + zone.width && p.y >= zone.y;
        }
        property real mag: overDock && dock.shown && !menu.visible ? 1 : 0
        Behavior on mag {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
        // Left edge of the unmagnified row, and the mouse position relative to it
        readonly property real baseLeft: (area.width - layout.width) / 2
        readonly property real mouseX: areaHover.point.position.x - baseLeft
        function scaleAt(x0) {
            const d = Math.abs(mouseX - x0);
            return d >= reach ? 1 : 1 + (maxScale - 1) * mag * (1 + Math.cos(Math.PI * d / reach)) / 2;
        }
        // Like macOS, the point under the mouse stays put: the row moves by `shift` so
        // that the mouse's unmagnified position falls on the same spot of the same item
        readonly property real shift: {
            if (mag <= 0 || mouseX <= 0)
                return 0; // left of the row: the left end stays put
            let left = 0; // magnified left edge of the current item
            for (const it of layout.list) {
                const w = it.kind === "sep" ? sepWidth : iconSize * scaleAt(it.x0) + cellGap;
                const l0 = it.x0 - it.w0 / 2;
                if (mouseX < l0 + it.w0)
                    return mouseX - (left + (mouseX - l0) / it.w0 * w);
                left += w;
            }
            return layout.width - left; // right of the row: the right end stays put
        }

        // Glass colors: dark or light variant
        readonly property bool light: Theme.macLight || (!Theme.mac && Theme.themeLight)
        function tone(dark, light) { return dock.light ? light : dark; }

        function activate(it) {
            const target = t => `window = "address:0x${t.address.replace(/^0x/, "")}"`;
            if (it.kind === "min") {
                const win = target(it.wins[0]);
                Hypr.dispatch(`hl.dsp.window.move({ workspace = "${workspace.name}", follow = false, ${win} })`,
                             `hl.dsp.focus({ ${win} })`, `hl.dsp.window.bring_to_top()`);
            } else if (it.wins.length === 0) {
                if (it.entry)
                    Launcher.launch(it.entry, false);
            } else {
                const i = it.wins.findIndex(t => t.activated);
                if (i >= 0 && it.wins.length === 1)
                    Hypr.dispatch(`hl.dsp.window.move({ workspace = "special:minimized", follow = false, ${target(it.wins[0])} })`);
                else
                    Hypr.dispatch(`hl.dsp.focus({ ${target(it.wins[(i + 1) % it.wins.length])} })`, `hl.dsp.window.bring_to_top()`);
            }
        }

        // Only a mask: when hidden, areaHover only sees the mouse in this strip
        Item {
            id: edge
            anchors.bottom: parent.bottom
            width: parent.width
            height: 2
        }

        // The dock goes inside area: so its HoverHandler stays active even when
        // the mouse is over the buttons (their MouseAreas don't steal the hover)
        Item {
            id: area
            anchors.fill: parent
            HoverHandler { id: areaHover }

            // The unmagnified dock plus the room the icons grow into above it: the mouse
            // inside magnifies. Its sides are where the box edge under the mouse sits
            // (shift keeps that end fixed), so the magnified box never leaves it there
            Item {
                id: zone
                x: dock.baseLeft - dock.padX
                anchors.bottom: box.bottom
                width: dock.layout.width + dock.padX * 2
                height: box.height + dock.grow
            }

            // Soft shadow: two faint, slightly larger rectangles below the box
            Repeater {
                model: Theme.contrast ? 0 : 2

                Rectangle {
                    required property int index
                    readonly property int spread: 2 + index * 4
                    x: box.x - spread
                    y: box.y - spread + 3
                    width: box.width + spread * 2
                    height: box.height + spread * 2
                    radius: box.radius + spread
                    color: Qt.rgba(0, 0, 0, dock.tone(0.10, 0.05) / (index + 1))
                }
            }

            // Frosted glass without blur: translucent fill, dark outer stroke, and a
            // top-lit gradient with a light inner stroke
            Rectangle {
                id: box
                // Follows the row (min 64 wide, centered on it)
                x: row.x + (row.width - width) / 2
                anchors.bottom: parent.bottom
                anchors.bottomMargin: dock.shown ? Theme.gap : -height
                width: Math.max(row.width + dock.padX * 2, 64)
                height: dock.boxHeight
                radius: 18
                color: Theme.withAlpha(Theme.bgSolid, Theme.contrast ? 1 : dock.tone(0.45, 0.4))
                border.width: 1
                border.color: Theme.contrast ? Theme.border : Qt.rgba(0, 0, 0, dock.tone(0.35, 0.12))

                Behavior on anchors.bottomMargin {
                    NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    visible: !Theme.contrast
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: parent.radius - 1
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, dock.tone(0.18, 0.7))
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.rgba(1, 1, 1, dock.tone(0.14, 0.55)) }
                        GradientStop { position: 1; color: Qt.rgba(1, 1, 1, dock.tone(0.05, 0.35)) }
                    }
                }
            }

            // Taller than the box: magnified icons grow upwards out of it. Placed by
            // hand (not centered) so the icon under the mouse doesn't drift
            Row {
                id: row
                x: dock.baseLeft + dock.shift
                anchors.bottom: box.bottom
                height: dock.iconSize * dock.maxScale + dock.padBottom

                Repeater {
                    model: ScriptModel { values: dock.layout.list }

                    Item {
                        id: item

                        required property var modelData
                        readonly property bool sep: modelData.kind === "sep"
                        readonly property bool minimized: modelData.kind === "min"
                        // At rest (mag 0) the mouse position isn't even read
                        readonly property real size: dock.iconSize * (dock.mag > 0 ? dock.scaleAt(modelData.x0) : 1)

                        width: sep ? dock.sepWidth : size + dock.cellGap
                        height: row.height

                        // Separator, centered on the unmagnified icons
                        Rectangle {
                            visible: item.sep
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: dock.padBottom + dock.iconSize * 0.2
                            width: 1
                            height: dock.iconSize * 0.6
                            color: Theme.contrast ? Theme.border : dock.tone(Qt.rgba(1, 1, 1, 0.25), Qt.rgba(0, 0, 0, 0.18))
                        }

                        Image {
                            id: icon
                            visible: !item.sep
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: dock.padBottom
                            width: item.size
                            height: item.size
                            sourceSize: Qt.size(dock.iconSize * 2, dock.iconSize * 2)
                            source: item.sep ? "" : Quickshell.iconPath(item.modelData.entry?.icon ?? item.modelData.appId, "application-x-executable")
                            opacity: item.minimized ? 0.4 : 1
                        }

                        // Dot below the apps with windows on this workspace
                        Rectangle {
                            visible: item.modelData.kind === "app" && item.modelData.wins.length > 0
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            width: 4
                            height: 4
                            radius: 2
                            color: Theme.withAlpha(Theme.fg, 0.6)
                        }

                        MouseArea {
                            id: mouse
                            visible: !item.sep
                            anchors.fill: icon
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: m => {
                                if (m.button === Qt.LeftButton) {
                                    dock.activate(item.modelData);
                                } else if (item.modelData.entry) {
                                    menu.app = item.modelData;
                                    menu.icon = icon;
                                    menu.open();
                                }
                            }
                        }

                        Tooltip {
                            target: icon
                            above: true
                            text: item.sep ? "" : item.minimized ? item.modelData.wins[0].title
                                : item.modelData.entry?.name ?? item.modelData.appId
                            show: mouse.containsMouse && !menu.visible
                        }
                    }
                }
            }
        }

        // Right-click menu, above the icon
        BarPopup {
            id: menu

            property var app: null
            readonly property string appId: app?.entry?.id ?? ""
            // The icon clicked; if a window change rebuilds the icons, it falls back to the box
            property Item icon: null

            target: icon ?? box
            anchor.rect.y: -Theme.popupGap
            anchor.rect.height: target.height
            anchor.edges: Edges.Top
            anchor.gravity: Edges.Top
            implicitWidth: Math.max(160, pinRow.implicitWidth + 12)
            implicitHeight: pinRow.implicitHeight + 12

            TrayMenu.MenuRow {
                id: pinRow
                x: 6
                y: 6
                width: menu.width - 12
                label: dock.pinned.includes(menu.appId) ? I18n.tr("Remove from Dock") : I18n.tr("Keep in Dock")
                onActivated: {
                    dock.togglePin(menu.appId);
                    menu.close();
                }
            }
        }
    }
}
