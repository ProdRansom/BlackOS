import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

// One full-screen surface on the compositor's background layer:
// every app window opens on top of it, like a wallpaper you can click.
Window {
    id: win
    title: "BlackOS"
    color: "#05030a"
    visible: true
    width: Screen.width
    height: Screen.height

    LayerShell.Window.scope: "blackos-desktop"
    LayerShell.Window.layer: LayerShell.Window.LayerBackground
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom
                             | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand

    Desktop {
        anchors.fill: parent
    }

    NotificationPopups {}
}
