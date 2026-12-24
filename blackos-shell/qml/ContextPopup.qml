import QtQuick

Item {
    id: cp
    anchors.fill: parent
    visible: false

    property real iconSize: 40
    property var entries: []
    property var item: null
    property int index: -1
    property real px: 0
    property real py: 0
    property bool confirming: false
    property string confirmText: ""
    property string confirmAct: ""
    property string confirmButton: "Yes"

    signal chosen(string act, var item, int index)

    function openFor(list, it, idx, x, y) {
        entries = list
        item = it
        index = idx
        px = x
        py = y
        confirming = false
        visible = true
    }
    function ask(text, act, button, it, idx) {
        confirmText = text
        confirmAct = act
        confirmButton = button
        item = it
        index = idx
        confirming = true
        visible = true
    }
    function close() {
        visible = false
        confirming = false
    }

    // clicking anywhere else closes it
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: cp.close()
    }
    Rectangle {
        anchors.fill: parent
        color: "#99000000"
        visible: cp.confirming
    }

    Rectangle {
        id: menuBox
        visible: !cp.confirming
        readonly property real rowH: 32
        width: 200
        height: cp.entries.length * rowH + 12
        radius: 12
        color: "#f5080510"
        border.width: 1
        border.color: "#99C9A0FF"
        x: (cp.px + cp.iconSize / 2 + 8 + width < cp.width) ? cp.px + cp.iconSize / 2 + 8
                                                               : Math.max(8, cp.px - cp.iconSize / 2 - 8 - width)
        y: Math.max(8, Math.min(cp.height - height - 8, cp.py - height / 2))
        Column {
            x: 6
            y: 6
            width: parent.width - 12
            Repeater {
                model: cp.entries
                delegate: Rectangle {
                    required property var modelData
                    width: parent.width
                    height: menuBox.rowH
                    radius: 8
                    color: rowArea.containsMouse ? "#33B98BFF" : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: modelData.danger ? "#FF9AA8" : "#F1E8FF"
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var a = modelData.act
                            var it = cp.item
                            var i = cp.index
                            cp.close()
                            cp.chosen(a, it, i)
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: confirmBox
        visible: cp.confirming
        width: Math.min(380, cp.width - 40)
        height: 140
        radius: 14
        color: "#f8080510"
        border.width: 2
        border.color: "#99C9A0FF"
        x: (cp.width - width) / 2
        y: (cp.height - height) / 2
        MouseArea { anchors.fill: parent }
        Text {
            x: 20
            y: 20
            width: parent.width - 40
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            text: cp.confirmText
            color: "#F1E8FF"
            font.pixelSize: 15
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            spacing: 14
            Rectangle {
                width: 120
                height: 36
                radius: 18
                color: cancelArea.containsMouse ? "#44B98BFF" : "#26B98BFF"
                Text { anchors.centerIn: parent; text: "Cancel"; color: "#F1E8FF"; font.pixelSize: 14 }
                MouseArea {
                    id: cancelArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cp.close()
                }
            }
            Rectangle {
                width: 140
                height: 36
                radius: 18
                color: okArea.containsMouse ? "#CC8A3A55" : "#AA8A3A55"
                Text { anchors.centerIn: parent; text: cp.confirmButton; color: "#FFE3E8"; font.pixelSize: 14 }
                MouseArea {
                    id: okArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        var a = cp.confirmAct
                        var it = cp.item
                        var i = cp.index
                        cp.close()
                        cp.chosen(a, it, i)
                    }
                }
            }
        }
    }
}
