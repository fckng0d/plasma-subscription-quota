import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    property var metric: ({})
    property string layoutMode: "stack"
    property string barScope: "value"
    property bool showWindowLabels: false
    property string windowLabelPosition: "left"
    property string windowLabelAlign: "center"
    property bool showBar: true
    property bool showReset: false
    property string fontFamily: ""
    property int windowPx: 9
    property int valuePx: 16
    property int resetPx: 8
    property int barHeight: 3
    property int valueWeight: Font.Bold
    property int windowWeight: Font.Medium
    property int resetWeight: Font.Normal

    spacing: 1

    readonly property bool labelVisible: showWindowLabels && windowLabelPosition !== "hidden"
    readonly property int labelAlignMode: windowLabelAlign === "left"
        ? Text.AlignLeft : (windowLabelAlign === "right" ? Text.AlignRight : Text.AlignHCenter)
    readonly property bool valueVisible: layoutMode !== "bar_only"
    readonly property bool belowBarVisible: showBar
        && (layoutMode === "stack" || layoutMode === "inline" || layoutMode === "bar_only")

    Text {
        visible: root.labelVisible && root.windowLabelPosition === "above"
        Layout.fillWidth: true
        text: root.metric.label || ""
        horizontalAlignment: root.labelAlignMode
        font.family: root.fontFamily
        font.pixelSize: root.windowPx
        font.weight: root.windowWeight
        color: Kirigami.Theme.disabledTextColor
    }

    RowLayout {
        spacing: 4

        Text {
            visible: root.labelVisible && root.windowLabelPosition === "left"
            text: root.metric.label || ""
            font.family: root.fontFamily
            font.pixelSize: root.windowPx
            font.weight: root.windowWeight
            color: Kirigami.Theme.disabledTextColor
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            spacing: 1

            RowLayout {
                spacing: 4

                PanelBar {
                    visible: root.showBar && root.layoutMode === "bar_value"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: root.barHeight
                    value: root.metric.left
                    accent: root.metric.color
                    barHeight: root.barHeight
                }

                Text {
                    id: valueText
                    visible: root.valueVisible
                    text: root.metric.valueText || ""
                    font.family: root.fontFamily
                    font.pixelSize: root.valuePx
                    font.weight: root.valueWeight
                    color: root.metric.color || Kirigami.Theme.textColor
                    Layout.alignment: Qt.AlignVCenter
                }

                PanelBar {
                    visible: root.showBar && root.layoutMode === "value_bar"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.fillWidth: true
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: root.barHeight
                    value: root.metric.left
                    accent: root.metric.color
                    barHeight: root.barHeight
                }
            }

            PanelBar {
                visible: root.belowBarVisible
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: root.barScope === "block"
                Layout.preferredHeight: root.barHeight
                Layout.preferredWidth: root.barScope === "block"
                    ? 0 : (root.valueVisible ? valueText.implicitWidth : Math.max(30, root.valuePx * 3))
                value: root.metric.left
                accent: root.metric.color
                barHeight: root.barHeight
            }

            Text {
                visible: root.showReset && (root.metric.resetText || "") !== ""
                Layout.alignment: Qt.AlignHCenter
                text: root.metric.resetText || ""
                font.family: root.fontFamily
                font.pixelSize: root.resetPx
                font.weight: root.resetWeight
                color: Kirigami.Theme.disabledTextColor
            }
        }

        Text {
            visible: root.labelVisible && root.windowLabelPosition === "right"
            text: root.metric.label || ""
            font.family: root.fontFamily
            font.pixelSize: root.windowPx
            font.weight: root.windowWeight
            color: Kirigami.Theme.disabledTextColor
            Layout.alignment: Qt.AlignVCenter
        }
    }

    Text {
        visible: root.labelVisible && root.windowLabelPosition === "below"
        Layout.fillWidth: true
        text: root.metric.label || ""
        horizontalAlignment: root.labelAlignMode
        font.family: root.fontFamily
        font.pixelSize: root.windowPx
        font.weight: root.windowWeight
        color: Kirigami.Theme.disabledTextColor
    }
}
