import QtQuick
import QtCore
import Qt.labs.folderlistmodel

Item {
    id: df
    visible: false
    property var items: []
    property var meta: ({})
    property bool querying: false
    readonly property string script: Sys.dataDir + "/desktop_info.py"

    FolderListModel {
        id: flm
        folder: StandardPaths.writableLocation(StandardPaths.DesktopLocation)
        showDirs: true
        showDotAndDotDot: false
        showHidden: false
        sortField: FolderListModel.Name
        onCountChanged: df.rebuild()
        onStatusChanged: df.rebuild()
    }

    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

    function iconFor(isDir, suffix) {
        if (isDir) return "folder"
        var map = {
            png: "image-x-generic", jpg: "image-x-generic", jpeg: "image-x-generic",
            gif: "image-x-generic", webp: "image-x-generic", svg: "image-x-generic",
            pdf: "application-pdf", txt: "text-x-generic", md: "text-x-generic",
            log: "text-x-generic", mp3: "audio-x-generic", wav: "audio-x-generic",
            ogg: "audio-x-generic", flac: "audio-x-generic", mp4: "video-x-generic",
            mkv: "video-x-generic", webm: "video-x-generic", zip: "package-x-generic",
            gz: "package-x-generic", tar: "package-x-generic", iso: "media-optical",
            blend: "application-x-blender", desktop: "application-x-executable"
        }
        return map[suffix] || "application-octet-stream"
    }

    function rebuild() {
        if (flm.status !== FolderListModel.Ready) return
        var out = []
        var need = []
        for (var i = 0; i < flm.count; ++i) {
            var fname = flm.get(i, "fileName")
            var fpath = String(flm.get(i, "filePath"))
            var isDir = flm.get(i, "fileIsDir")
            var suffix = String(fname).split(".").pop().toLowerCase()
            var m = df.meta[fpath]
            if (m === undefined) need.push(fpath)
            var label = fname
            if (suffix === "desktop") label = (m && m.name) ? m.name : fname.slice(0, -8)
            var icon = iconFor(isDir, suffix)
            var thumb = (!isDir && ["png", "jpg", "jpeg", "gif", "webp", "bmp", "svg"].indexOf(suffix) >= 0) ? String(flm.get(i, "fileUrl")) : ""
            if (suffix === "desktop" && m && m.icon) icon = (m.icon.charAt(0) === "/") ? "file://" + m.icon : m.icon
            var kind = isDir ? "dir" : "file"
            if (suffix === "desktop") kind = (m && m.type === "Application") ? "launcher" : "link"
            else if (m && m.link) kind = "shortcut"
            out.push({ name: label, icon: icon, thumb: thumb, cmd: (suffix === "desktop" ? "gio launch " : "xdg-open ") + q(fpath), kind: kind, path: fpath, appId: fname })
        }
        items = out
        if (need.length > 0 && !querying) {
            querying = true
            var asked = need
            Sys.exec("python3 " + q(script) + " " + need.map(q).join(" "), function(stdout, stderr) {
                var m = df.meta
                try {
                    var info = JSON.parse(stdout)
                    for (var k in info) m[k] = info[k]
                } catch (e) { console.log("desktop info failed", e, stderr) }
                // never ask twice for the same file, even if the lookup failed
                for (var j = 0; j < asked.length; ++j)
                    if (m[asked[j]] === undefined) m[asked[j]] = { name: "", icon: "", type: "", link: false }
                df.meta = m
                df.querying = false
                df.rebuild()
            })
        }
    }
    Component.onCompleted: rebuild()
}
