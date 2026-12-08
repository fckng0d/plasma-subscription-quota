import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    property var entry: ({})
    property string fontFamily: ""
    property string labelPosition: "above"
    property string labelAlign: "center"
    property string windowLabelPosition: "left"
    property string windowLabelAlign: "center"
    property string metricLayout: "stack"
    property string barScope: "value"
    property int captionPx: 10
    property int windowPx: 9
    property int valuePx: 16
    property int resetPx: 8
    property int barHeight: 3
    property int captionWeight: Font.Medium
    property int valueWeight: Font.Bold
    property int windowWeight: Font.Medium
    property int resetWeight: Font.Normal
    property int metricSpacing: 6

    spacing: 2

    readonly property int labelAlignMode: labelAlign === "left"
        ? Text.AlignLeft : (labelAlign === "right" ? Text.AlignRight : Text.AlignHCenter)

    Text {
        visible: root.entry.showCaption === true && root.labelPosition === "above"
        Layout.fillWidth: true
        text: root.entry.caption || ""
        horizontalAlignment: root.labelAlignMode
        font.family: root.fontFamily
        font.pixelSize: root.captionPx
        font.weight: root.captionWeight
        color: Kirigami.Theme.disabledTextColor
    }

    RowLayout {
        spacing: root.metricSpacing

        Text {
            visible: root.entry.showCaption === true && root.labelPosition === "left"
            text: root.entry.caption || ""
            font.family: root.fontFamily
            font.pixelSize: root.captionPx
            font.weight: root.captionWeight
            color: Kirigami.Theme.disabledTextColor
            Layout.alignment: Qt.AlignVCenter
        }

        Repeater {
            model: root.entry.metrics || []

            delegate: PanelMetric {
                required property var modelData
                Layout.alignment: Qt.AlignVCenter
                metric: modelData
                layoutMode: root.metricLayout
                barScope: root.barScope
                showWindowLabels: root.entry.showWindowLabels === true
                windowLabelPosition: root.windowLabelPosition
                windowLabelAlign: root.windowLabelAlign
                showBar: root.entry.showBar === true
                showReset: root.entry.showReset === true
                fontFamily: root.fontFamily
                windowPx: root.windowPx
                valuePx: root.valuePx
                resetPx: root.resetPx
                barHeight: root.barHeight
                valueWeight: root.valueWeight
                windowWeight: root.windowWeight
                resetWeight: root.resetWeight
            }
        }

        Text {
            visible: root.entry.showCaption === true && root.labelPosition === "right"
            text: root.entry.caption || ""
            font.family: root.fontFamily
            font.pixelSize: root.captionPx
            font.weight: root.captionWeight
            color: Kirigami.Theme.disabledTextColor
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
