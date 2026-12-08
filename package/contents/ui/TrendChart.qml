import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: chartRoot

    property var chart: null
    property int rangeDays: 7
    property real scale: 1
    property string fontFamily: ""
    property color accent: Kirigami.Theme.highlightColor
    property string partialLabel: "partial"
    property string resetLabel: "resets"

    readonly property var days: chart && chart.days ? chart.days : []
    readonly property real maxValue: {
        var maximum = 1;
        for (var i = 0; i < days.length; i++) {
            maximum = Math.max(maximum, Number(days[i].value) || 0);
        }
        return maximum;
    }
    readonly property int labelPx: Math.max(7, Math.round(8 * scale))
    readonly property int datePx: rangeDays <= 7
        ? labelPx
        : Math.max(8, Math.round(7 * scale))
    readonly property real columnGap: Math.max(1, Math.round(3 * scale))
    readonly property real columnWidth: days.length > 0
        ? Math.max(1, (width - columnGap * (days.length - 1)) / days.length)
        : 0

    function dateText(day) {
        if (!day || !day.date) return "";
        var date = new Date(day.date + "T12:00:00");
        return Qt.formatDate(date, "dd.MM");
    }

    function valueText(day, index) {
        var value = Number(day.value) || 0;
        var show = rangeDays <= 7 || index % 5 === 0 || index === days.length - 1;
        if (!show) return "";
        if (value > 0) return Math.round(value) + "%" + (day.partial ? "*" : "");
        return day.partial ? "*" : "";
    }

    function tooltipText(day) {
        if (!day) return "";
        var parts = [day.date, Math.round(Number(day.value) || 0) + "%"];
        if (day.partial) parts.push(partialLabel);
        if (day.resets && day.resets.length > 0) {
            var times = [];
            for (var i = 0; i < day.resets.length; i++) {
                var reset = new Date(day.resets[i]);
                if (!isNaN(reset.getTime())) {
                    times.push(Qt.formatDateTime(reset, "HH:mm"));
                }
            }
            parts.push((times.length > 0 ? times.join(", ") : day.resets.length)
                + " " + resetLabel);
        }
        return parts.join(" · ");
    }

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.round(180 * scale)

        Row {
            anchors.fill: parent
            spacing: chartRoot.columnGap

            Repeater {
                model: chartRoot.days

                delegate: Item {
                    required property var modelData
                    required property int index
                    width: chartRoot.columnWidth
                    height: parent ? parent.height : 0

                    PlasmaComponents3.Label {
                        id: valueLabel
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: chartRoot.valueText(modelData, index)
                        font.family: chartRoot.fontFamily
                        font.pixelSize: chartRoot.labelPx
                        color: Kirigami.Theme.disabledTextColor
                    }

                    Item {
                        id: barArea
                        anchors.top: valueLabel.bottom
                        anchors.bottom: dateBox.top
                        anchors.left: parent.left
                        anchors.right: parent.right

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.max(3, Math.round(parent.width * (chartRoot.rangeDays <= 7 ? 0.35 : 0.72)))
                            height: Math.max(1, Math.round(parent.height
                                * (Number(modelData.value) || 0) / chartRoot.maxValue))
                            radius: Math.min(3, Math.round(width / 3))
                            color: chartRoot.accent
                            opacity: modelData.partial ? 0.45 : (modelData.value > 0 ? 1 : 0.16)
                            border.width: modelData.partial ? 1 : 0
                            border.color: Kirigami.Theme.neutralTextColor
                        }

                        Rectangle {
                            visible: modelData.resets && modelData.resets.length > 0
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 3
                            height: 3
                            radius: 1.5
                            color: Kirigami.Theme.neutralTextColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            PlasmaComponents3.ToolTip.visible: containsMouse
                            PlasmaComponents3.ToolTip.text: chartRoot.tooltipText(modelData)
                        }
                    }

                    Item {
                        id: dateBox
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: chartRoot.rangeDays <= 7
                            ? Math.round(14 * chartRoot.scale)
                            : Math.round(32 * chartRoot.scale)

                        PlasmaComponents3.Label {
                            anchors.centerIn: parent
                            text: chartRoot.dateText(modelData)
                            rotation: chartRoot.rangeDays <= 7 ? 0 : -90
                            font.family: chartRoot.fontFamily
                            font.pixelSize: chartRoot.datePx
                            color: Kirigami.Theme.disabledTextColor
                        }
                    }
                }
            }
        }
    }
}
