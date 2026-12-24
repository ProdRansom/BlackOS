import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

// Popups in the top-right corner, above every app window.
Window {
    id: pop
    title: "BlackOS Notifications"
    color: "transparent"
    width: 400
    height: Math.max(1, stack.implicitHeight + 20)
    visible: Notifs.popups.length > 0

    LayerShell.Window.scope: "blackos-notifications"
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorRight
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone

    NotificationStack { id: stack; x: 10; y: 10; width: pop.width - 20 }
}
