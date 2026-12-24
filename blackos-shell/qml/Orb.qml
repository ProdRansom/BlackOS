import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: orb

    property real cx: 0
    property real cy: 0
    property real t: 0
    property real iconSize: 40
    property real labelSize: 12
    property real ringRadius: 100
    property real baseAngle: 0
    property real speed: 0.1
    property string label: ""
    property var iconSource: ""
    property bool isWindow: false
    property bool dimmed: false
    property string thumb: ""

    signal triggered()
    signal secondary()
    signal blast()

    property real pull: 0
    readonly property bool hover: area.containsMouse

    property real shownBase: baseAngle
    Behavior on shownBase { NumberAnimation { duration: 450; easing.type: Easing.InOutQuad } }
    property real shownRadius: ringRadius
    Behavior on shownRadius { NumberAnimation { duration: 450; easing.type: Easing.InOutQuad } }

    readonly property real ang: shownBase + t * speed + pull * 7
    readonly property real rad: shownRadius * (1 - pull * pull)

    width: iconSize
    height: width
    x: cx + rad * Math.cos(ang) - width / 2
    y: cy + rad * 0.88 * Math.sin(ang) - height / 2
    z: hover ? 20 : 0
    scale: (hover ? 1.18 : 1) * (1 - 0.85 * pull * pull)
    opacity: (pull < 0.8 ? 1 : (1 - pull) / 0.2) * (dimmed ? 0.55 : 1)
    Behavior on scale { enabled: orb.pull === 0; NumberAnimation { duration: 120 } }

    SequentialAnimation {
        id: pullAnim
        NumberAnimation { target: orb; property: "pull"; from: 0; to: 1; duration: 650; easing.type: Easing.InQuad }
        ScriptAction { script: { orb.blast(); orb.triggered(); orb.pull = 0 } }
    }

    // hover glow
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 1.55
        height: width
        radius: width / 2
        color: "#26B98BFF"
        opacity: orb.hover ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Rectangle {
            anchors.centerIn: parent
            width: orb.width * 1.25
            height: width
            radius: width / 2
            color: "#40C9A0FF"
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "#d90e0818"
        border.width: orb.isWindow ? 2 : 1
        border.color: orb.hover ? "#F0D6FF" : (orb.isWindow ? "#E2B8FF" : "#aaB98BFF")
        Behavior on border.color { ColorAnimation { duration: 160 } }
    }
    // picture preview, if this item is an image
    Loader {
        id: thumbLoader
        anchors.centerIn: parent
        width: parent.width * 0.86
        height: width
        active: orb.thumb !== ""
        source: "Thumb.qml"
        onStatusChanged: if (status === Loader.Error && source != Qt.resolvedUrl("ThumbPlain.qml")) source = "ThumbPlain.qml"
        onLoaded: item.source = Qt.binding(function() { return orb.thumb })
    }
    readonly property bool thumbShown: thumbLoader.item !== null && thumbLoader.item.status === Image.Ready
    Kirigami.Icon {
        visible: !orb.thumbShown
        anchors.centerIn: parent
        width: parent.width * 0.6
        height: width
        source: orb.iconSource
        fallback: "application-x-executable"
    }
    Rectangle {
        visible: orb.isWindow
        width: Math.max(6, orb.width * 0.16)
        height: width
        radius: width / 2
        color: orb.dimmed ? "#8E86A8" : "#7CFFB2"
        anchors.right: parent.right
        anchors.top: parent.top
    }
    Text {
            visible: area.containsMouse
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 3
        width: orb.hover ? Math.max(orb.width * 2.4, implicitWidth) : orb.width * 2.4
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideMiddle
        style: Text.Outline
        styleColor: "#0a0614"
        text: orb.label
        color: "#E6D9FF"
        font.pixelSize: orb.labelSize
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (pullAnim.running) return
            if (mouse.button === Qt.RightButton) { orb.secondary(); return }
            pullAnim.start()
        }
    }
}
