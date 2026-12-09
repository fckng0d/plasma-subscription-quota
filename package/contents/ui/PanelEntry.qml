import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    property var entry: ({})
    property string fontFamily: ""
    property string labelPosition: "above"
    property string labelAlign: "center"
    property string iconPosition: "left"
    property int iconPadding: 4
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
    property string iconFile: ""
    property int iconPx: Math.max(8, Math.round(captionPx * 1.2))

    spacing: 2

    readonly property int labelAlignMode: labelAlign === "left"
        ? Text.AlignLeft : (labelAlign === "right" ? Text.AlignRight : Text.AlignHCenter)
    readonly property bool showIconNow: entry.showIcon === true
        && iconFile !== "" && iconPosition !== "hidden"
    readonly property bool showCaptionNow: entry.showCaption === true
        && labelPosition !== "hidden"

    RowLayout {
        visible: root.showIconNow && root.iconPosition === "above"
        Layout.alignment: root.labelAlign === "left" ? Qt.AlignLeft
            : root.labelAlign === "right" ? Qt.AlignRight : Qt.AlignHCenter

        ProviderIconImage {
            iconFile: root.iconFile
            implicitWidth: root.iconPx
            implicitHeight: root.iconPx
            Layout.leftMargin: root.iconPadding
            Layout.rightMargin: root.iconPadding
        }
    }

    RowLayout {
        visible: root.showCaptionNow && root.labelPosition === "above"
        Layout.alignment: root.labelAlign === "left" ? Qt.AlignLeft
            : root.labelAlign === "right" ? Qt.AlignRight : Qt.AlignHCenter

        Text {
            text: root.entry.caption || ""
            font.family: root.fontFamily
            font.pixelSize: root.captionPx
            font.weight: root.captionWeight
            color: Kirigami.Theme.disabledTextColor
        }
    }

    RowLayout {
        spacing: root.metricSpacing

        ProviderIconImage {
            iconFile: root.iconFile
            visible: root.showIconNow && root.iconPosition === "left"
            implicitWidth: root.iconPx
            implicitHeight: root.iconPx
            Layout.leftMargin: root.iconPadding
            Layout.rightMargin: root.iconPadding
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            visible: root.showCaptionNow && root.labelPosition === "left"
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
            visible: root.showCaptionNow && root.labelPosition === "right"
            text: root.entry.caption || ""
            font.family: root.fontFamily
            font.pixelSize: root.captionPx
            font.weight: root.captionWeight
            color: Kirigami.Theme.disabledTextColor
            Layout.alignment: Qt.AlignVCenter
        }

        ProviderIconImage {
            iconFile: root.iconFile
            visible: root.showIconNow && root.iconPosition === "right"
            implicitWidth: root.iconPx
            implicitHeight: root.iconPx
            Layout.leftMargin: root.iconPadding
            Layout.rightMargin: root.iconPadding
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
