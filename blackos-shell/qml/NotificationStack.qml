import QtQuick

// The column of notification cards (newest on top).
Column {
    spacing: 10
    Repeater {
        model: Notifs.popups
        NotificationCard {
            required property var modelData
            note: modelData
            onDismissed: (id) => Notifs.dismiss(id)
            onInvoked: (id, key) => Notifs.invoke(id, key)
        }
    }
}
