import QtQuick

Item {
    id: bar
    property real value: 0
    property color accent: "transparent"
    property int barHeight: 3

    implicitWidth: 40
    implicitHeight: barHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.09)
    }

    Rectangle {
        width: parent.width * Math.max(0, Math.min(100, bar.value)) / 100
        height: parent.height
        radius: height / 2
        color: bar.accent
    }
}
