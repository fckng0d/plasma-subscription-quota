import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

Item {
    id: card

    property string title: ""
    property string resetText: ""
    property int value: -1
    property color accent: Kirigami.Theme.disabledTextColor
    property bool highlighted: false
    property string fontFamily: "Adwaita Sans"
    property real scale: 1

    property int cardHeight: 60
    property int padding: 10
    property int barHeight: 5
    property int radius: 12
    property int titleWeight: Font.Medium
    property int valueWeight: Font.Bold
    property int titlePx: 0
    property int resetPx: 0
    property int valuePx: 0

    readonly property real barValue: Math.max(0, Math.min(100, value))

    Layout.fillWidth: true
    implicitHeight: Math.round(cardHeight * scale)
    Layout.preferredHeight: implicitHeight
    Layout.maximumHeight: implicitHeight

    Rectangle {
        anchors.fill: parent
        radius: Math.round(card.radius * card.scale)
        color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, card.highlighted ? 0.09 : 0)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Math.round(card.padding * card.scale)
        spacing: Math.round(4 * card.scale)

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            ColumnLayout {
                spacing: 1

                PlasmaComponents3.Label {
                    text: card.title
                    font.family: card.fontFamily
                    font.pixelSize: card.titlePx > 0 ? card.titlePx : Math.round(15 * card.scale)
                    font.weight: card.titleWeight
                }

                PlasmaComponents3.Label {
                    visible: card.resetText !== ""
                    text: card.resetText
                    font.family: card.fontFamily
                    font.pixelSize: card.resetPx > 0 ? card.resetPx : Math.round(12 * card.scale)
                    color: Kirigami.Theme.disabledTextColor
                }
            }

            Item {
                Layout.fillWidth: true
            }

            PlasmaComponents3.Label {
                text: card.value < 0 ? "?" : card.value + "%"
                font.family: card.fontFamily
                font.pixelSize: card.valuePx > 0 ? card.valuePx : Math.round(26 * card.scale)
                font.weight: card.valueWeight
                color: card.accent
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.round(card.barHeight * card.scale)
            radius: Math.round(card.barHeight * card.scale) / 2
            color: Qt.rgba(1, 1, 1, 0.08)

            Rectangle {
                width: parent.width * card.barValue / 100
                height: parent.height
                radius: parent.radius
                color: card.accent
            }
        }
    }
}
