import QtQuick
import org.kde.kirigami as Kirigami

// The BlackOS desktop scene: backdrop, clock, black hole menu and the orbit.
Item {
    id: scene

    readonly property real k: Math.max(width / 3840, height / 2160)
    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property real discR: 262 * k
    readonly property real iconSize: Math.max(34, discR * 0.46)
    readonly property real labelSize: Math.max(11, discR * 0.12)
    readonly property real orbitSpeed: 0.13

    readonly property var pinned: [
        { name: "Firefox",  icon: "firefox-esr", cmd: "firefox-esr || firefox" },
        { name: "Files",    icon: "system-file-manager",    cmd: "dolphin" },
        { name: "Terminal", icon: "utilities-terminal",     cmd: "konsole" },
        { name: "Calc",     icon: "accessories-calculator", cmd: "kcalc" },
        { name: "Settings", icon: "preferences-system",     cmd: "systemsettings" },
        { name: "Software", icon: "plasmadiscover",         cmd: "plasma-discover" }
    ]
    readonly property var menuItems: [
        { name: "Files",    icon: "system-file-manager", cmd: "dolphin", action: "" },
        { name: "Settings", icon: "preferences-system",  cmd: "systemsettings", action: "" },
        { name: "Search",   icon: "system-search",       cmd: "krunner", action: "" },
        { name: "Software", icon: "plasmadiscover",      cmd: "plasma-discover", action: "" },
        { name: "Network",  icon: "network-wireless",    cmd: "plasmawindowed org.kde.plasma.networkmanagement || systemsettings kcm_networkmanagement", action: "" },
        { name: "Volume",   icon: "audio-volume-high",   cmd: "", action: "volume" },
        { name: "Power",    icon: "system-shutdown",     cmd: "", action: "power" }
    ]

    readonly property var desktopItems: desktopLoader.item ? desktopLoader.item.items : []
    property var hidden: []
    readonly property var allItems: pinned.filter(function(p) { return hidden.indexOf(p.cmd) < 0 }).concat(desktopItems)
    readonly property real radiusMax: Math.min((height / 2 - iconSize * 1.3) / 0.88, width / 2 - iconSize)
    readonly property real ringGap: Math.max(discR * 0.65, (iconSize + labelSize * 1.4 + 8) / 0.88)
    readonly property int maxRings: Math.max(1, Math.floor((radiusMax - discR * 2.0) / ringGap) + 1)
    readonly property int winCount: windowsLoader.item ? windowsLoader.item.count : 0
    readonly property var winLayout: fill(winCount, 0)
    readonly property int winRings: Math.max(1, winLayout.length > 0 ? winLayout[winLayout.length - 1].ring + 1 : 0)
    readonly property var layout: fill(allItems.length, winRings)
    readonly property int usedRings: Math.max(winRings, layout.length > 0 ? layout[layout.length - 1].ring + 1 : 0)
    readonly property string volScript: Sys.dataDir + "/volume_info.sh"

    property real t: 0
    property real burst: 0
    property bool menuOpen: false
    property bool volOpen: false
    property bool powerOpen: false
    property int vol: 50
    property bool muted: false
    property var now: new Date()
    property bool dropHover: false
    FontLoader { id: clockFont; source: Qt.resolvedUrl("fonts/RCRocket-Regular.otf") }

    onMenuOpenChanged: { if (!menuOpen) { volOpen = false; powerOpen = false } }

    function ringR(r) { return discR * 2.0 + r * ringGap }
    function ringSpeed(r) { return orbitSpeed * Math.pow(0.85, r) }
    function capOf(ring) { return Math.max(3, Math.floor(2 * Math.PI * ringR(ring) * 0.94 / (iconSize * 2.6))) }
    function fill(n, startRing) {
        var out = []
        var ring = startRing
        var placed = 0
        while (placed < n && ring < maxRings) {
            var cnt = Math.min(capOf(ring), n - placed)
            for (var s = 0; s < cnt; ++s) out.push({ ring: ring, slot: s, count: cnt })
            placed += cnt
            ring++
        }
        return out
    }
    function blast() { blastAnim.restart() }
    function run(cmd) {
        Sys.run(cmd)
    }
    function refreshVolume() {
        Sys.exec("sh " + q(volScript), function(out, err) {
            try {
                var o = JSON.parse(out)
                scene.vol = o.volume
                scene.muted = (o.muted === "yes")
            } catch (e) { console.log("volume parse failed", e, out, err) }
        })
    }
    function setVolume(p) {
        scene.vol = Math.max(0, Math.min(100, Math.round(p)))
        volTimer.restart()
    }
    function toggleMute() {
        scene.muted = !scene.muted
        scene.run("pactl set-sink-mute @DEFAULT_SINK@ toggle")
    }

    Timer { interval: 33; running: true; repeat: true; onTriggered: scene.t += 0.033 }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: scene.now = new Date() }
    Timer { id: volTimer; interval: 120; onTriggered: scene.run("pactl set-sink-volume @DEFAULT_SINK@ " + scene.vol + "%") }
    NumberAnimation { id: blastAnim; target: scene; property: "burst"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }
    Loader { id: desktopLoader; source: "DesktopFolder.qml" }
    Loader { id: windowsLoader; source: "WindowList.qml" }

    readonly property var uninstallMap: ({ "kcalc": "org.kde.kcalc.desktop" })

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    function loadHidden() {
        Sys.exec("cat \"$HOME/.config/blackos/hidden.txt\" 2>/dev/null", function(out) {
            scene.hidden = out.split("\n").filter(function(l) { return l.length > 0 })
        })
    }
    function hideItem(cmd) {
        scene.hidden = scene.hidden.concat([cmd])
        run("(mkdir -p \"$HOME/.config/blackos\" && echo " + q(cmd) + " >> \"$HOME/.config/blackos/hidden.txt\")")
    }
    function openContext(kind, item, index, px, py) {
        var e = [{ label: "Open", act: "open" }]
        if (kind === "window") {
            e.push({ label: "Minimize", act: "minimize" })
            e.push({ label: "Close window", act: "close", danger: true })
        } else if (kind === "app") {
            e.push({ label: "Remove from desktop", act: "hide" })
            if (uninstallMap[item.cmd]) e.push({ label: "Uninstall\u2026", act: "uninstall", danger: true })
        } else if (item.kind === "launcher" || item.kind === "link" || item.kind === "shortcut") {
            e.push({ label: "Remove from desktop", act: "trash", danger: true })
            if (item.kind === "launcher") e.push({ label: "Uninstall\u2026", act: "uninstall", danger: true })
        } else {
            e.push({ label: "Move to Trash", act: "trash", danger: true })
        }
        ctx.openFor(e, item, index, px, py)
    }
    function contextAction(act, item, index) {
        if (act === "open") {
            if (item.isWindow) windowsLoader.item.activate(index)
            else run(item.cmd)
        } else if (act === "minimize") {
            windowsLoader.item.minimize(index)
        } else if (act === "close") {
            windowsLoader.item.close(index)
        } else if (act === "hide") {
            hideItem(item.cmd)
        } else if (act === "uninstall") {
            run("plasma-discover appstream://" + (item.kind === "launcher" ? item.appId : uninstallMap[item.cmd]))
        } else if (act === "trash") {
            var link = (item.kind === "launcher" || item.kind === "link" || item.kind === "shortcut")
            ctx.ask(item.kind === "shortcut" ? "Remove \"" + item.name + "\" from the orbit? The original stays where it is."
                  : link ? "Remove \"" + item.name + "\" from the desktop? Any app it opens stays installed."
                         : "Move \"" + item.name + "\" to the Trash?",
                    "confirm-trash", link ? "Remove" : "Move to Trash", item, index)
        } else if (act === "confirm-trash") {
            run("gio trash " + q(item.path))
        }
    }
    Timer { interval: 500; running: true; onTriggered: scene.loadHidden() }

    // drag and drop onto the black hole: link the item into the Desktop folder
    function addToDesktop(urls) {
        var parts = []
        for (var i = 0; i < urls.length; ++i) {
            var u = String(urls[i])
            var p = ""
            if (u.indexOf("file://") === 0) p = decodeURIComponent(u.substring(7))
            else if (u.indexOf("applications:") === 0) p = "/usr/share/applications/" + u.substring(13).replace(/^\/+/, "")
            if (p.length === 0) continue
            parts.push("[ \"$(dirname " + q(p) + ")\" = \"$D\" ] || ln -s -- " + q(p) + " \"$D/\"")
        }
        if (parts.length === 0) return
        run("(D=\"$(xdg-user-dir DESKTOP 2>/dev/null || echo \"$HOME/Desktop\")\"; " + parts.join("; ") + ")")
        blast()
    }

    // backdrop: your Blender render, centered and cropped to fill
    Rectangle { anchors.fill: parent; color: "#05030a" }
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("bg.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }

    // clicking empty space closes the menu
    MouseArea { anchors.fill: parent; onClicked: scene.menuOpen = false }

    // slow pulse on the rim
    Rectangle {
        x: scene.cx - scene.discR
        y: scene.cy - scene.discR
        width: scene.discR * 2
        height: width
        radius: width / 2
        color: "transparent"
        border.width: Math.max(2, scene.discR * 0.03)
        border.color: "#E2B8FF"
        SequentialAnimation on opacity {
            loops: Animation.Infinite
            NumberAnimation { from: 0.0; to: 0.45; duration: 1800; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.45; to: 0.0; duration: 1800; easing.type: Easing.InOutSine }
        }
    }

    // faint orbit guide lines, one per ring in use
    Repeater {
        model: scene.usedRings
        Rectangle {
            required property int index
            readonly property real r: scene.ringR(index)
            x: scene.cx - r
            y: scene.cy - r
            width: r * 2
            height: r * 2
            radius: r
            color: "transparent"
            border.width: 1
            border.color: "#26C9A0FF"
            transform: Scale { origin.y: height / 2; yScale: 0.88 }
        }
    }

    ContextPopup {
        id: ctx
        z: 100
        iconSize: scene.iconSize
        onChosen: (act, item, index) => scene.contextAction(act, item, index)
    }

    // date and time, drawn behind the orbiting items
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: scene.height * 0.07
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(scene.now, "h:mm AP")
            color: "#F1E8FF"
            opacity: 0.92
            font.pixelSize: Math.max(34, scene.height * 0.095)
            font.family: clockFont.name
            style: Text.Outline
            styleColor: "#0a0614"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(scene.now, "dddd, MMMM d")
            color: "#D9C8FF"
            opacity: 0.85
            font.family: clockFont.name
            font.pixelSize: Math.max(16, scene.height * 0.032)
            style: Text.Outline
            styleColor: "#0a0614"
        }
    }

    // click area over the black disc
    MouseArea {
        x: scene.cx - scene.discR
        y: scene.cy - scene.discR
        width: scene.discR * 2
        height: width
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            var dx = mouse.x - width / 2
            var dy = mouse.y - height / 2
            if (dx * dx + dy * dy <= width * width / 4) scene.menuOpen = !scene.menuOpen
        }
    }

    // drop zone over the black hole
    DropArea {
        readonly property real r: scene.discR * 1.35
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: width
        onEntered: (drag) => { drag.accepted = drag.hasUrls; scene.dropHover = drag.hasUrls }
        onExited: scene.dropHover = false
        onDropped: (drop) => {
            scene.dropHover = false
            if (drop.hasUrls) { scene.addToDesktop(drop.urls); drop.acceptProposedAction() }
        }
    }
    Rectangle {
        property real r: scene.discR * (scene.dropHover ? 1.12 : 1.0)
        Behavior on r { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: width
        radius: r
        color: "transparent"
        border.width: Math.max(3, scene.discR * 0.05)
        border.color: "#F0D6FF"
        opacity: scene.dropHover ? 0.9 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: scene.cy + scene.discR * 1.2
        text: "Drop to add to orbit"
        color: "#F1E8FF"
        style: Text.Outline
        styleColor: "#0a0614"
        font.pixelSize: Math.max(14, scene.labelSize * 1.3)
        opacity: scene.dropHover ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    // open windows: they take the inner ring(s)
    Repeater {
        model: windowsLoader.item ? windowsLoader.item.model : 0
        delegate: Orb {
            required property int index
            required property var model
            readonly property var lay: scene.winLayout[index] || ({ ring: 0, slot: 0, count: 1 })
            visible: index < scene.winLayout.length
            cx: scene.cx
            cy: scene.cy
            t: scene.t
            iconSize: scene.iconSize
            labelSize: scene.labelSize
            ringRadius: scene.ringR(lay.ring)
            baseAngle: lay.ring * 0.7 + lay.slot * 2 * Math.PI / lay.count
            speed: scene.ringSpeed(lay.ring)
            label: model.display
            iconSource: model.decoration
            isWindow: true
            dimmed: model.IsMinimized === true
            onBlast: scene.blast()
            onTriggered: { scene.menuOpen = false; windowsLoader.item.activate(index) }
            onSecondary: scene.openContext("window", { name: model.display, isWindow: true }, index, x + width / 2, y + height / 2)
        }
    }

    // apps and Desktop items
    Repeater {
        model: scene.layout.length
        delegate: Orb {
            required property int index
            readonly property var it: scene.allItems[index] || ({ name: "", icon: "", cmd: "" })
            readonly property var lay: scene.layout[index] || ({ ring: 1, slot: 0, count: 1 })
            cx: scene.cx
            cy: scene.cy
            t: scene.t
            iconSize: scene.iconSize
            labelSize: scene.labelSize
            ringRadius: scene.ringR(lay.ring)
            baseAngle: lay.ring * 0.7 + lay.slot * 2 * Math.PI / lay.count
            speed: scene.ringSpeed(lay.ring)
            label: it.name
            iconSource: it.icon
            thumb: it.thumb || ""
            onBlast: scene.blast()
            onTriggered: { scene.menuOpen = false; scene.run(it.cmd) }
            onSecondary: scene.openContext(it.kind ? "desktop" : "app", it, index, x + width / 2, y + height / 2)
        }
    }

    // blast: flash, shock ring, particles
    Rectangle {
        visible: scene.burst > 0 && scene.burst < 1
        readonly property real r: scene.discR * (0.6 + scene.burst * 1.6)
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: width
        radius: r
        color: Qt.rgba(0.95, 0.88, 1.0, 0.9 * Math.pow(1 - scene.burst, 2))
    }
    // full-screen flash
    Rectangle {
        anchors.fill: parent
        visible: scene.burst > 0 && scene.burst < 0.35
        color: Qt.rgba(0.82, 0.68, 1.0, 0.22 * (1 - scene.burst / 0.35))
    }
    // second, delayed shock ring
    Rectangle {
        readonly property real b: Math.max(0, (scene.burst - 0.15) / 0.85)
        visible: b > 0 && b < 1
        readonly property real r: scene.discR * (1 + b * 4.2)
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: width
        radius: r
        color: "transparent"
        border.width: 2
        border.color: Qt.rgba(1.0, 0.85, 0.95, 0.6 * (1 - b))
        transform: Scale { origin.y: height / 2; yScale: 0.88 }
    }
    Rectangle {
        visible: scene.burst > 0 && scene.burst < 1
        readonly property real r: scene.discR * (1 + scene.burst * 3.2)
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: width
        radius: r
        color: "transparent"
        border.width: 3
        border.color: Qt.rgba(0.85, 0.7, 1.0, 0.8 * (1 - scene.burst))
    }
    Repeater {
        model: 72
        Rectangle {
            required property int index
            readonly property real a: index * 2.39996
            readonly property real d: scene.discR * (0.8 + scene.burst * (1.6 + (index % 9) * 0.5))
            x: scene.cx + d * Math.cos(a) - width / 2
            y: scene.cy + d * Math.sin(a) - height / 2
            width: (3 + (index % 3)) * (1 + 5 * (1 - scene.burst) * (index % 2))
            height: 3 + (index % 3)
            radius: height / 2
            rotation: a * 180 / Math.PI
            color: index % 2 ? "#E8D2FF" : "#B98BFF"
            opacity: (scene.burst > 0 && scene.burst < 1) ? 1 - scene.burst : 0
        }
    }

    // circular start menu, sized to cover just the black hole
    Rectangle {
        id: menu
        readonly property real r: scene.discR * 1.12
        x: scene.cx - r
        y: scene.cy - r
        width: r * 2
        height: r * 2
        radius: r
        color: "#f0080510"
        border.width: 2
        border.color: "#99C9A0FF"
        scale: scene.menuOpen ? 1 : 0.1
        opacity: scene.menuOpen ? 1 : 0
        visible: opacity > 0.01
        Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        MouseArea { anchors.fill: parent; onClicked: scene.menuOpen = false }
        Repeater {
            model: scene.menuItems
            Item {
                id: mi
                required property var modelData
                required property int index
                readonly property real a: -Math.PI / 2 + index * 2 * Math.PI / scene.menuItems.length
                width: Math.max(28, menu.r * 0.46)
                height: width
                x: menu.r + menu.r * 0.64 * Math.cos(a) - width / 2
                y: menu.r + menu.r * 0.64 * Math.sin(a) - height / 2
                scale: miArea.containsMouse ? 1.2 : 1
                Behavior on scale { NumberAnimation { duration: 100 } }
                Kirigami.Icon {
                    anchors.fill: parent
                    source: mi.modelData.icon
                }
                MouseArea {
                    id: miArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (mi.modelData.action === "volume") {
                            scene.powerOpen = false
                            scene.volOpen = !scene.volOpen
                            if (scene.volOpen) scene.refreshVolume()
                            return
                        }
                        if (mi.modelData.action === "power") {
                            scene.volOpen = false
                            scene.powerOpen = !scene.powerOpen
                            return
                        }
                        scene.menuOpen = false
                        scene.blast()
                        scene.run(mi.modelData.cmd)
                    }
                }
            }
        }
    }

    // volume panel, slides out under the menu
    Rectangle {
        id: volPanel
        readonly property real w: Math.max(250, scene.discR * 3.6)
        x: scene.cx - w / 2
        y: scene.cy + menu.r + 16
        width: w
        height: 46
        radius: 23
        color: "#f0080510"
        border.width: 2
        border.color: "#99C9A0FF"
        scale: scene.volOpen ? 1 : 0.6
        opacity: scene.volOpen ? 1 : 0
        visible: opacity > 0.01
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 150 } }

        Item {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            height: 30
            Kirigami.Icon {
                anchors.fill: parent
                source: (scene.muted || scene.vol === 0) ? "audio-volume-muted"
                      : scene.vol < 40 ? "audio-volume-low"
                      : scene.vol < 75 ? "audio-volume-medium" : "audio-volume-high"
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: scene.toggleMute() }
        }
        Item {
            id: track
            x: 54
            width: volPanel.width - 54 - 64
            height: parent.height
            readonly property real frac: scene.muted ? 0 : scene.vol / 100
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 6; radius: 3; color: "#33C9A0FF" }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * track.frac; height: 6; radius: 3; color: "#B98BFF" }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: parent.width * track.frac - width / 2
                width: 16
                height: 16
                radius: 8
                color: "#F1E8FF"
            }
            MouseArea {
                id: volArea
                anchors.fill: parent
                onPressed: (m) => {
                    if (scene.muted) { scene.muted = false; scene.run("pactl set-sink-mute @DEFAULT_SINK@ 0") }
                    scene.setVolume(m.x / width * 100)
                }
                onPositionChanged: (m) => { if (volArea.pressed) scene.setVolume(m.x / width * 100) }
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: scene.muted ? "muted" : scene.vol + "%"
            color: "#E6D9FF"
            font.pixelSize: 13
        }
    }

    // power panel: shut down, restart, log out
    Rectangle {
        id: powerPanel
        readonly property var actions: [
            { label: "Lock",      icon: "system-lock-screen", cmd: "dbus-send --session --type=method_call --dest=org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.Lock || loginctl lock-session" },
            { label: "Shut down", icon: "system-shutdown", cmd: "systemctl poweroff" },
            { label: "Restart",   icon: "system-reboot",   cmd: "systemctl reboot" },
            { label: "Log out",   icon: "system-log-out",  cmd: "" }
        ]
        readonly property real w: Math.max(440, scene.discR * 4.6)
        x: scene.cx - w / 2
        y: scene.cy + menu.r + 16
        width: w
        height: 56
        radius: 28
        color: "#f0080510"
        border.width: 2
        border.color: "#99C9A0FF"
        scale: scene.powerOpen ? 1 : 0.6
        opacity: scene.powerOpen ? 1 : 0
        visible: opacity > 0.01
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 150 } }
        Row {
            anchors.centerIn: parent
            spacing: 8
            Repeater {
                model: powerPanel.actions
                Rectangle {
                    id: pb
                    required property var modelData
                    width: (powerPanel.width - 48) / powerPanel.actions.length
                    height: 40
                    radius: 20
                    color: pbArea.containsMouse ? "#40C9A0FF" : "transparent"
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Kirigami.Icon { width: 22; height: 22; source: pb.modelData.icon; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: pb.modelData.label; color: "#E6D9FF"; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                    }
                    MouseArea {
                        id: pbArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            scene.powerOpen = false
                            scene.menuOpen = false
                            if (pb.modelData.cmd === "") Sys.logout()
                            else scene.run(pb.modelData.cmd)
                        }
                    }
                }
            }
        }
    }
}
