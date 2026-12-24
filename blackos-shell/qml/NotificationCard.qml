import QtQuick
import org.kde.kirigami as Kirigami

// One notification popup card.
Rectangle {
    id: card
    required property var note
    signal dismissed(int id)
    signal invoked(int id, string key)

    width: parent ? parent.width : 360
    height: content.implicitHeight + 28
    radius: 18
    color: "#f20e0818"
    border.width: note.critical ? 2 : 1
    border.color: note.critical ? "#FF8FA8" : "#99C9A0FF"

    // slide in from the right
    opacity: 0
    transform: Translate { id: slide; x: 40 }
    Component.onCompleted: { opacity = 1; slide.x = 0 }
    Behavior on opacity { NumberAnimation { duration: 220 } }

    MouseArea {
        anchors.fill: parent
        cursorShape: card.note.hasDefault ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: card.note.hasDefault ? card.invoked(card.note.id, "default") : card.dismissed(card.note.id)
    }

    Row {
        id: content
        x: 14
        y: 14
        width: parent.width - 28
        spacing: 12

        Kirigami.Icon {
            width: 40
            height: 40
            source: card.note.icon || "preferences-desktop-notification"
            fallback: "preferences-desktop-notification"
        }
        Column {
            width: content.width - 52
            spacing: 4
            Text {
                width: parent.width - 22
                text: card.note.appName || "Notification"
                color: "#B9A6E8"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: card.note.summary
                color: "#F1E8FF"
                font.pixelSize: 15
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
            Text {
                visible: text.length > 0
                width: parent.width
                text: card.note.body
                color: "#D9C8FF"
                font.pixelSize: 13
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
                onLinkActivated: (link) => Qt.openUrlExternally(link)
            }
            Row {
                visible: card.note.actions.length > 0
                spacing: 8
                topPadding: 4
                Repeater {
                    model: card.note.actions
                    Rectangle {
                        id: ab
                        required property var modelData
                        width: abText.implicitWidth + 24
                        height: 28
                        radius: 14
                        color: abArea.containsMouse ? "#55B98BFF" : "#30B98BFF"
                        Text { id: abText; anchors.centerIn: parent; text: ab.modelData.label; color: "#F1E8FF"; font.pixelSize: 12 }
                        MouseArea {
                            id: abArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.invoked(card.note.id, ab.modelData.key)
                        }
                    }
                }
            }
        }
    }

    // close button
    Text {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        text: "\u2715"
        color: closeArea.containsMouse ? "#FFFFFF" : "#9C8CC8"
        font.pixelSize: 14
        MouseArea {
            id: closeArea
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: card.dismissed(card.note.id)
        }
    }
}
