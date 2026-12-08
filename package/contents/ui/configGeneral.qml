import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasma5support as P5Support

KCM.SimpleKCM {
    id: page

    property string cfg_panelMode: "all"
    property string cfg_panelIds: ""
    property string cfg_windowMode: "all"
    property string cfg_windowIds: ""
    property string cfg_connectionLabels: "{}"
    property string cfg_providerDisplay: ""
    property string cfg_providerOrder: "opencode-go,openai"
    property string cfg_windowLabelLanguage: "en"
    property alias cfg_refreshHidden: hiddenCheck.checked
    property alias cfg_autoRefresh: autoRefreshCheck.checked
    property alias cfg_showPanel: showPanelCheck.checked
    property string cfg_panelMetricLayout: "inline"
    property string cfg_panelBarScope: "block"
    property string cfg_panelLabelPosition: "left"
    property string cfg_panelLabelAlign: "center"
    property string cfg_panelWindowLabelPosition: "left"
    property string cfg_panelWindowLabelAlign: "center"
    property alias cfg_panelCaptionScale: panelCaptionSizeSpin.value
    property alias cfg_panelWindowScale: panelWindowSizeSpin.value
    property alias cfg_panelValueScale: panelValueSizeSpin.value
    property alias cfg_panelResetScale: panelResetSizeSpin.value

    property alias cfg_monochrome: monochromeCheck.checked
    property alias cfg_backgroundOpacity: backgroundSpin.value
    property alias cfg_colorBrightness: brightnessSpin.value

    property string cfg_fontChoice: "Adwaita Sans"
    property alias cfg_panelScale: panelScaleSpin.value
    property alias cfg_panelPadding: panelPaddingSpin.value
    property alias cfg_panelBarHeight: panelBarHeightSpin.value
    property string cfg_panelValueWeight: "DemiBold"
    property string cfg_panelCaptionWeight: "Normal"

    property alias cfg_popupScale: popupScaleSpin.value
    property alias cfg_windowPadding: windowPaddingSpin.value
    property alias cfg_windowSpacing: windowSpacingSpin.value
    property alias cfg_windowBarHeight: windowBarHeightSpin.value
    property alias cfg_windowSectionSpacing: windowSectionSpacingSpin.value
    property alias cfg_windowSeparator: windowSeparatorCheck.checked
    property alias cfg_windowCardHeight: windowCardHeightSpin.value
    property alias cfg_windowCardRadius: windowCardRadiusSpin.value
    property string cfg_windowValueWeight: "Bold"
    property string cfg_windowTitleWeight: "Medium"
    property alias cfg_popupTitleScale: popupTitleSizeSpin.value
    property alias cfg_popupProviderScale: popupProviderSizeSpin.value
    property alias cfg_popupWindowScale: popupWindowSizeSpin.value
    property alias cfg_popupValueScale: popupValueSizeSpin.value
    property alias cfg_popupResetScale: popupResetSizeSpin.value
    property alias cfg_popupUpdatedScale: popupUpdatedSizeSpin.value

    property alias cfg_showResetDate: resetDateCheck.checked
    property alias cfg_showResetCountdown: resetCountdownCheck.checked

    property string cfg_updatedMode: "time"
    property string cfg_percentMode: "left"
    property string cfg_relativeUnits: "en"
    property string cfg_resetFormat: "short"
    property string cfg_updatedFormat: "short"

    property alias cfg_warnBelow: warnSpin.value
    property alias cfg_lowBelow: lowSpin.value

    property var connectionRows: []
    property var providerPoll: ({})
    property var panelMap: ({})
    property var windowMap: ({})
    property string connectionStatus: ""
    property string addMode: ""
    property var providerDisplay: ({})
    property int displayRevision: 0
    property var pendingPoll: ({})
    property bool markerOpen: false
    property bool markerWritten: false

    readonly property var providerDefaults: ({
        "opencode-go": {
            "panelWindow": "monthly",
            "panelWindows": ["monthly"],
            "windowWindows": ["rolling", "weekly", "monthly"],
            "panelWindowLabels": true,
            "windowLabels": ({}),
            "panelCaption": true,
            "panelBar": true,
            "panelReset": false,
            "panelLabel": "",
        },
        "openai": {
            "panelWindow": "weekly",
            "panelWindows": ["weekly"],
            "windowWindows": ["rolling", "weekly"],
            "panelWindowLabels": true,
            "windowLabels": ({}),
            "panelCaption": true,
            "panelBar": true,
            "panelReset": false,
            "panelLabel": "",
        }
    })

    readonly property var timeFormatModel: [
        { label: "Полный (д ч м с)", value: "full" },
        { label: "Без секунд (д ч м)", value: "short" },
        { label: "Дни и часы (д ч)", value: "dh" },
        { label: "Часы и минуты (ч м)", value: "hm" },
        { label: "Две крупные единицы", value: "compact" },
        { label: "Только крупная единица", value: "largest" },
        { label: "Кратко (1.5д)", value: "decimal" },
        { label: "Часы:минуты:секунды", value: "clock" },
        { label: "Часы:минуты", value: "clockHM" },
        { label: "Всего минут", value: "minutes" },
        { label: "Всего часов", value: "hours" }
    ]

    function weightIndex(value, fallback) {
        for (var i = 0; i < page.weightModel.length; i++) {
            if (page.weightModel[i].value === value) return i;
        }
        return fallback;
    }

    function fontIndex(value) {
        var values = ["Adwaita Sans", "Noto Sans", "Fira Sans", "System"];
        var index = values.indexOf(value);
        return index < 0 ? 0 : index;
    }

    function formatIndex(value) {
        for (var i = 0; i < page.timeFormatModel.length; i++) {
            if (page.timeFormatModel[i].value === value) return i;
        }
        return 1;
    }

    readonly property var weightModel: [
        { label: "Тонкий", value: "Normal" },
        { label: "Средний", value: "Medium" },
        { label: "Полужирный", value: "DemiBold" },
        { label: "Жирный", value: "Bold" },
        { label: "Очень жирный", value: "Black" }
    ]

    readonly property string scriptsDir: {
        var url = String(Qt.resolvedUrl("../scripts/"));
        if (url.indexOf("file://") === 0) url = url.substring(7);
        return decodeURIComponent(url);
    }
    readonly property string connectionsPath: scriptsDir + "/subscription-quota-connections"
    readonly property string loginPath: scriptsDir + "/subscription-quota-chatgpt-login"
    readonly property string statePath: scriptsDir + "/subscription-quota-state"

    function shq(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'";
    }

    function copyObject(source) {
        return JSON.parse(JSON.stringify(source));
    }

    function loadDisplay() {
        var parsed = ({});
        if (page.cfg_providerDisplay) {
            try {
                parsed = JSON.parse(page.cfg_providerDisplay) || ({});
            } catch (error) {
                parsed = ({});
            }
        }
        page.providerDisplay = page.normalizeDisplay(parsed);
        page.displayRevision++;
    }

    function normalizeDisplay(raw) {
        var result = ({});
        for (var provider in page.providerDefaults) {
            var defaults = page.providerDefaults[provider];
            var current = raw[provider] || ({});
            result[provider] = {
                panelWindow: current.panelWindow || defaults.panelWindow,
                panelWindows: Array.isArray(current.panelWindows) && current.panelWindows.length > 0
                    ? current.panelWindows.slice()
                    : (current.panelWindow ? [current.panelWindow] : defaults.panelWindows.slice()),
                panelWindowLabels: current.panelWindowLabels !== undefined
                    ? current.panelWindowLabels === true : defaults.panelWindowLabels,
                windowLabels: current.windowLabels && typeof current.windowLabels === "object"
                    ? page.copyObject(current.windowLabels) : ({}),
                windowWindows: Array.isArray(current.windowWindows)
                    ? current.windowWindows : defaults.windowWindows.slice(),
                panelCaption: current.panelCaption !== undefined
                    ? current.panelCaption === true : defaults.panelCaption,
                panelBar: current.panelBar !== undefined
                    ? current.panelBar === true : defaults.panelBar,
                panelReset: current.panelReset !== undefined
                    ? current.panelReset === true : defaults.panelReset,
                panelLabel: current.panelLabel || "",
            };
        }
        return result;
    }

    function displayValue(provider, key) {
        page.displayRevision;
        var group = page.providerDisplay[provider];
        if (group && group[key] !== undefined) return group[key];
        var defaults = page.providerDefaults[provider] || ({});
        return defaults[key];
    }

    function updateDisplay(provider, key, value) {
        var next = page.copyObject(page.providerDisplay);
        if (!next[provider]) next[provider] = page.copyObject(page.providerDefaults[provider]);
        next[provider][key] = value;
        page.providerDisplay = next;
        page.displayRevision++;
        page.cfg_providerDisplay = JSON.stringify(next);
    }

    function notifyWidget() {
        markerWriter.connectSource("python3 " + page.shq(page.statePath) + " revision-set");
    }

    function windowList(provider) {
        var value = page.displayValue(provider, "windowWindows");
        return Array.isArray(value) ? value.slice() : [];
    }

    function windowChecked(provider, key) {
        return page.windowList(provider).indexOf(key) !== -1;
    }

    function toggleWindow(provider, key, checked) {
        var current = page.windowList(provider);
        var index = current.indexOf(key);
        if (checked && index === -1) current.push(key);
        if (!checked && index !== -1) current.splice(index, 1);
        var order = ["rolling", "weekly", "monthly"];
        current.sort(function (a, b) {
            return order.indexOf(a) - order.indexOf(b);
        });
        page.updateDisplay(provider, "windowWindows", current);
    }

    function panelWindowList(provider) {
        var value = page.displayValue(provider, "panelWindows");
        return Array.isArray(value) ? value.slice() : [];
    }

    function panelWindowChecked(provider, key) {
        return page.panelWindowList(provider).indexOf(key) !== -1;
    }

    function togglePanelWindow(provider, key, checked) {
        var current = page.panelWindowList(provider);
        var index = current.indexOf(key);
        if (checked && index === -1) current.push(key);
        if (!checked && index !== -1) current.splice(index, 1);
        var order = ["rolling", "weekly", "monthly"];
        current.sort(function (a, b) {
            return order.indexOf(a) - order.indexOf(b);
        });
        page.updateDisplay(provider, "panelWindows", current);
    }

    function windowDefaultLabel(key) {
        var en = page.cfg_windowLabelLanguage === "en";
        if (key === "rolling") return en ? "5h" : "5ч";
        if (key === "weekly") return en ? "Week" : "Нед";
        if (key === "monthly") return en ? "Month" : "Мес";
        return "";
    }

    function windowLabelValue(provider, key) {
        var labels = page.displayValue(provider, "windowLabels") || ({});
        return labels[key] || "";
    }

    function updateWindowLabel(provider, key, text) {
        var labels = page.copyObject(page.displayValue(provider, "windowLabels") || ({}));
        if (text.trim() === "") delete labels[key];
        else labels[key] = text.trim();
        page.updateDisplay(provider, "windowLabels", labels);
    }

    function pollMinutes(provider) {
        var entry = page.providerPoll[provider];
        if (entry && entry.pollMinutes !== undefined) return Number(entry.pollMinutes);
        return provider === "openai" ? 2 : 10;
    }

    function queuePoll(provider, minutes) {
        var next = page.copyObject(page.pendingPoll);
        next[provider] = Math.max(1, Math.min(240, Math.round(Number(minutes) || 1)));
        page.pendingPoll = next;
        pollTimer.restart();
    }

    function savePendingPolls() {
        var parts = [];
        for (var provider in page.pendingPoll) {
            parts.push("python3 " + page.shq(page.connectionsPath) + " set-provider "
                + page.shq(provider) + " --minutes " + page.pendingPoll[provider]);
        }
        page.pendingPoll = ({});
        if (parts.length === 0) return;
        page.connectionStatus = "Сохраняю интервал...";
        connRunner.connectSource("/bin/sh -c " + page.shq(parts.join(" && ")));
    }

    function idsFromString(value) {
        var map = ({});
        var parts = String(value || "").split(",");
        for (var i = 0; i < parts.length; i++) {
            var id = parts[i].trim();
            if (id !== "") map[id] = true;
        }
        return map;
    }

    function idsToString(map) {
        var out = [];
        for (var key in map) {
            if (map[key]) out.push(key);
        }
        return out.join(",");
    }

    function syncMaps() {
        page.panelMap = page.idsFromString(page.cfg_panelIds);
        page.windowMap = page.idsFromString(page.cfg_windowIds);
    }

    function included(kind, id) {
        if (kind === "panel") {
            if (page.cfg_panelMode !== "selected") return true;
            return page.panelMap[id] === true;
        }
        if (page.cfg_windowMode !== "selected") return true;
        return page.windowMap[id] === true;
    }

    function allIdsMap() {
        var map = ({});
        for (var i = 0; i < page.connectionRows.length; i++) {
            map[page.connectionRows[i].id] = true;
        }
        return map;
    }

    function toggle(kind, id, checked) {
        var mode = kind === "panel" ? page.cfg_panelMode : page.cfg_windowMode;
        var map;
        if (mode === "selected") {
            map = kind === "panel" ? page.copyObject(page.panelMap) : page.copyObject(page.windowMap);
        } else {
            map = page.allIdsMap();
        }
        if (checked) map[id] = true;
        else delete map[id];
        if (kind === "panel") {
            page.panelMap = map;
            page.cfg_panelIds = page.idsToString(map);
            page.cfg_panelMode = "selected";
        } else {
            page.windowMap = map;
            page.cfg_windowIds = page.idsToString(map);
            page.cfg_windowMode = "selected";
        }
    }

    function connectionLabels() {
        try {
            return JSON.parse(page.cfg_connectionLabels || "{}") || ({});
        } catch (error) {
            return ({});
        }
    }

    function connectionLabelValue(row) {
        if (!row) return "";
        var map = page.connectionLabels();
        if (map[row.id]) return String(map[row.id]);
        return row.label || "";
    }

    function setConnectionLabel(row, text) {
        if (!row) return;
        var map = page.connectionLabels();
        var value = String(text || "").trim();
        if (value === "" || value === row.label) delete map[row.id];
        else map[row.id] = value;
        page.cfg_connectionLabels = JSON.stringify(map);
    }

    function reloadConnections() {
        if (connRunner.connectedSources.length > 0) return;
        connRunner.connectSource("python3 " + page.shq(page.connectionsPath) + " list");
    }

    function parseConnections(text) {
        try {
            var parsed = JSON.parse(String(text));
            var rows = parsed.connections || [];
            rows.sort(function (a, b) {
                var rank = function (row) {
                    if (row.provider === "opencode-go") return 0;
                    if (row.provider === "openai") return 1;
                    return 2;
                };
                var diff = rank(a) - rank(b);
                if (diff !== 0) return diff;
                return String(a.label).localeCompare(String(b.label));
            });
            page.connectionRows = rows;
            page.providerPoll = parsed.providers || ({});
            page.syncMaps();
            if (rows.length === 0) page.connectionStatus = "Нет подключений";
        } catch (error) {
            page.connectionStatus = "Не удалось прочитать список подключений";
        }
    }

    function writeMarker(open) {
        markerWriter.connectSource("python3 " + page.shq(page.statePath)
            + (open ? " marker-open" : " marker-closed"));
    }

    function configWindowActive() {
        var window = page.Window.window;
        return window ? (window.visible && window.active) : false;
    }

    function updateMarker() {
        var active = page.configWindowActive();
        if (active) {
            page.markerOpen = true;
            page.markerWritten = true;
            page.writeMarker(true);
        } else if (page.markerOpen || !page.markerWritten) {
            page.markerOpen = false;
            page.markerWritten = true;
            page.writeMarker(false);
        }
    }

    Component.onCompleted: {
        loadDisplay();
        reloadConnections();
        updateMarker();
        resetScrollTimer.restart();
    }

    Component.onDestruction: writeMarker(false)

    onVisibleChanged: {
        if (visible) {
            writeMarker(false);
            resetScrollTimer.restart();
        }
    }

    Timer {
        id: resetScrollTimer
        interval: 250
        repeat: false
        onTriggered: page.flickable.contentY = 0
    }

    Timer {
        id: pollTimer
        interval: 500
        repeat: false
        onTriggered: page.savePendingPolls()
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: page.updateMarker()
    }

    P5Support.DataSource {
        id: connRunner
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            var stdout = data["stdout"] || "";
            var stderr = data["stderr"] || "";
            if (source.indexOf(" list") !== -1) {
                page.parseConnections(stdout);
            } else {
                page.connectionStatus = stderr !== "" ? stderr : "Сохранено";
                page.reloadConnections();
                page.notifyWidget();
                if (source.indexOf(" add ") !== -1) {
                    connKeyField.text = "";
                }
            }
        }
    }

    P5Support.DataSource {
        id: markerWriter
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
        }
    }

    ColumnLayout {
        id: content
        width: Math.min(page.width - 32, 720)
        x: Math.max(16, (page.width - width) / 2)
        spacing: 10

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Кнопка «Применить» сохраняет отображение, оформление и режим обновления. Подключения, их подписи и интервалы опроса сохраняются сразу."
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Подключения"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 4
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Отметьте, где показывать подключение. Название подписи применяется кнопкой «Применить»."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: page.connectionRows

                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        Layout.minimumWidth: 84
                        text: modelData.provider === "openai" ? "ChatGPT" : "OpenCode"
                    }
                    TextField {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 120
                        Layout.maximumWidth: 220
                        placeholderText: "Название подписи"
                        text: page.connectionLabelValue(modelData)
                        onTextEdited: page.setConnectionLabel(modelData, text)
                        onEditingFinished: page.setConnectionLabel(modelData, text)
                    }
                    CheckBox {
                        text: "Панель"
                        checked: page.included("panel", modelData.id)
                        onClicked: page.toggle("panel", modelData.id, checked)
                    }
                    CheckBox {
                        text: "Окно"
                        checked: page.included("window", modelData.id)
                        onClicked: page.toggle("window", modelData.id, checked)
                    }
                    Button {
                        text: "Удалить"
                        onClicked: {
                            page.connectionStatus = "Удаляю...";
                            connRunner.connectSource(
                                "python3 " + page.shq(page.connectionsPath) + " remove "
                                + page.shq(modelData.id));
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Button {
                text: "Добавить подключение"
                onClicked: addProviderMenu.open()
            }
            Menu {
                id: addProviderMenu
                MenuItem {
                    text: "OpenCode · ключ"
                    onTriggered: {
                        page.addMode = "opencode-go";
                        connLabelField.text = "OpenCode Go";
                    }
                }
                MenuItem {
                    text: "ChatGPT · вход через браузер"
                    onTriggered: {
                        page.connectionStatus = "Ожидаю вход в браузере...";
                        connRunner.connectSource("python3 " + page.shq(page.loginPath));
                    }
                }
            }
            Button {
                text: "Обновить список"
                onClicked: page.reloadConnections()
            }
            Label {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                text: page.connectionStatus
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
            }
        }

        GridLayout {
            visible: page.addMode === "opencode-go"
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Название"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            TextField {
                id: connLabelField
                Layout.fillWidth: true
                Layout.maximumWidth: 320
                placeholderText: "Например, OpenCode Console"
            }

            Label {
                text: "Ключ OpenCode"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            TextField {
                id: connKeyField
                Layout.fillWidth: true
                Layout.maximumWidth: 320
                placeholderText: "oc_sk_..."
                echoMode: TextInput.Password
            }

            Item { Layout.fillWidth: true }
            Button {
                text: "Добавить OpenCode"
                onClicked: {
                    if (connLabelField.text.trim() === "" || connKeyField.text.trim() === "") {
                        page.connectionStatus = "Нужны название и ключ";
                        return;
                    }
                    page.connectionStatus = "Сохраняю...";
                    connRunner.connectSource(
                        "python3 " + page.shq(page.connectionsPath) + " add --provider opencode-go --label "
                        + page.shq(connLabelField.text) + " --key " + page.shq(connKeyField.text));
                }
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "OpenCode нужен ключ oc_sk_... из OpenCode Console. ChatGPT входит через браузер."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Обновление"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        CheckBox {
            id: autoRefreshCheck
            text: "Автоматически обновлять данные"
        }
        Label {
            visible: !autoRefreshCheck.checked
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Данные не будут обновляться сами. Кнопка «Обновить» в окне продолжит работать, а в окне появится пометка."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        CheckBox {
            id: hiddenCheck
            enabled: autoRefreshCheck.checked
            text: "Обновлять скрытые подписки в фоне"
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Провайдеры"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Порядок отображения"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: providerOrderBox
                Layout.preferredWidth: 280
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_providerOrder = currentValue
                model: [
                    { label: "OpenCode, затем ChatGPT", value: "opencode-go,openai" },
                    { label: "ChatGPT, затем OpenCode", value: "openai,opencode-go" }
                ]
                currentIndex: page.cfg_providerOrder === "openai,opencode-go" ? 1 : 0
            }

            Label {
                text: "Язык подписей окон"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: windowLabelLanguageBox
                Layout.preferredWidth: 280
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_windowLabelLanguage = currentValue
                model: [
                    { label: "Русский", value: "ru" },
                    { label: "English", value: "en" }
                ]
                currentIndex: page.cfg_windowLabelLanguage === "en" ? 1 : 0
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Для каждого провайдера: как часто опрашивать, что показывать в панели и какие окна показывать в окне. Интервал сохраняется сразу."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: openCodeColumn.implicitHeight + 24
            Layout.preferredHeight: implicitHeight
            radius: 8
            color: Qt.rgba(1, 1, 1, 0.04)

            ColumnLayout {
                id: openCodeColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 8

                Label {
                    text: "OpenCode"
                    font.weight: Font.DemiBold
                }
                Label {
                    text: "Подписка Go"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 10
                    rowSpacing: 8

                    Label {
                        text: "Опрос, минут"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    NoWheelSpinBox {
                        id: opencodePollSpin
                        from: 1
                        to: 240
                        Layout.preferredWidth: 110
                        value: page.pollMinutes("opencode-go")
                        onValueModified: page.queuePoll("opencode-go", value)
                    }

                    Label {
                        text: "Окна в панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "5 часов"
                            checked: page.panelWindowChecked("opencode-go", "rolling")
                            onClicked: page.togglePanelWindow("opencode-go", "rolling", checked)
                        }
                        CheckBox {
                            text: "Неделя"
                            checked: page.panelWindowChecked("opencode-go", "weekly")
                            onClicked: page.togglePanelWindow("opencode-go", "weekly", checked)
                        }
                        CheckBox {
                            text: "Месяц"
                            checked: page.panelWindowChecked("opencode-go", "monthly")
                            onClicked: page.togglePanelWindow("opencode-go", "monthly", checked)
                        }
                    }
                    Label {
                        text: "Заголовок в панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    TextField {
                        Layout.preferredWidth: 180
                        placeholderText: "Как у провайдера"
                        text: page.displayValue("opencode-go", "panelLabel")
                        onTextEdited: page.updateDisplay("opencode-go", "panelLabel", text)
                        onEditingFinished: page.updateDisplay("opencode-go", "panelLabel", text)
                    }

                    Label {
                        text: "Элементы панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "Подпись"
                            checked: page.displayValue("opencode-go", "panelCaption")
                            onClicked: page.updateDisplay("opencode-go", "panelCaption", checked)
                        }
                        CheckBox {
                            text: "Полоска"
                            checked: page.displayValue("opencode-go", "panelBar")
                            onClicked: page.updateDisplay("opencode-go", "panelBar", checked)
                        }
                        CheckBox {
                            text: "Сброс"
                            checked: page.displayValue("opencode-go", "panelReset")
                            onClicked: page.updateDisplay("opencode-go", "panelReset", checked)
                        }
                    }

                    Label {
                        text: "В окне"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "5 часов"
                            checked: page.windowChecked("opencode-go", "rolling")
                            onClicked: page.toggleWindow("opencode-go", "rolling", checked)
                        }
                        CheckBox {
                            text: "Неделя"
                            checked: page.windowChecked("opencode-go", "weekly")
                            onClicked: page.toggleWindow("opencode-go", "weekly", checked)
                        }
                        CheckBox {
                            text: "Месяц"
                            checked: page.windowChecked("opencode-go", "monthly")
                            onClicked: page.toggleWindow("opencode-go", "monthly", checked)
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: chatGptColumn.implicitHeight + 24
            Layout.preferredHeight: implicitHeight
            radius: 8
            color: Qt.rgba(1, 1, 1, 0.04)

            ColumnLayout {
                id: chatGptColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 8

                Label {
                    text: "ChatGPT"
                    font.weight: Font.DemiBold
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 10
                    rowSpacing: 8

                    Label {
                        text: "Опрос, минут"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    NoWheelSpinBox {
                        id: openaiPollSpin
                        from: 1
                        to: 240
                        Layout.preferredWidth: 110
                        value: page.pollMinutes("openai")
                        onValueModified: page.queuePoll("openai", value)
                    }

                    Label {
                        text: "Окна в панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "5 часов"
                            checked: page.panelWindowChecked("openai", "rolling")
                            onClicked: page.togglePanelWindow("openai", "rolling", checked)
                        }
                        CheckBox {
                            text: "Неделя"
                            checked: page.panelWindowChecked("openai", "weekly")
                            onClicked: page.togglePanelWindow("openai", "weekly", checked)
                        }
                    }
                    Label {
                        text: "Заголовок в панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    TextField {
                        Layout.preferredWidth: 180
                        placeholderText: "Как у провайдера"
                        text: page.displayValue("openai", "panelLabel")
                        onTextEdited: page.updateDisplay("openai", "panelLabel", text)
                        onEditingFinished: page.updateDisplay("openai", "panelLabel", text)
                    }

                    Label {
                        text: "Элементы панели"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "Подпись"
                            checked: page.displayValue("openai", "panelCaption")
                            onClicked: page.updateDisplay("openai", "panelCaption", checked)
                        }
                        CheckBox {
                            text: "Полоска"
                            checked: page.displayValue("openai", "panelBar")
                            onClicked: page.updateDisplay("openai", "panelBar", checked)
                        }
                        CheckBox {
                            text: "Сброс"
                            checked: page.displayValue("openai", "panelReset")
                            onClicked: page.updateDisplay("openai", "panelReset", checked)
                        }
                    }

                    Label {
                        text: "В окне"
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: "5 часов"
                            checked: page.windowChecked("openai", "rolling")
                            onClicked: page.toggleWindow("openai", "rolling", checked)
                        }
                        CheckBox {
                            text: "Неделя"
                            checked: page.windowChecked("openai", "weekly")
                            onClicked: page.toggleWindow("openai", "weekly", checked)
                        }
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Значения"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Показывать"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: percentModeBox
                Layout.preferredWidth: 200
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_percentMode = currentValue
                currentIndex: page.cfg_percentMode === "used" ? 1 : 0
                model: [
                    { label: "Остаток", value: "left" },
                    { label: "Использовано", value: "used" }
                ]
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Панель"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        CheckBox {
            id: showPanelCheck
            text: "Показывать лимиты в панели"
        }
        Label {
            visible: !showPanelCheck.checked
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Если выключено, в панели остаётся только значок. Окно по клику работает как обычно."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Раскладка лимитов"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: panelMetricBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelMetricLayout = currentValue
                currentIndex: page.cfg_panelMetricLayout === "inline" ? 1
                    : page.cfg_panelMetricLayout === "value_bar" ? 2
                    : page.cfg_panelMetricLayout === "bar_value" ? 3
                    : page.cfg_panelMetricLayout === "value_only" ? 4 : 0
                model: [
                    { label: "Значение над шкалой", value: "stack" },
                    { label: "Значение и шкала в строку", value: "inline" },
                    { label: "Значение, шкала справа", value: "value_bar" },
                    { label: "Шкала, значение справа", value: "bar_value" },
                    { label: "Только значение", value: "value_only" }
                ]
            }

            Label {
                text: "Ширина шкалы"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: barScopeBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelBarScope = currentValue
                currentIndex: page.cfg_panelBarScope === "block" ? 1 : 0
                model: [
                    { label: "По ширине значения", value: "value" },
                    { label: "По ширине блока", value: "block" }
                ]
            }

            Label {
                text: "Подпись провайдера"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: labelPositionBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelLabelPosition = currentValue
                currentIndex: page.cfg_panelLabelPosition === "left" ? 1
                    : page.cfg_panelLabelPosition === "right" ? 2
                    : page.cfg_panelLabelPosition === "hidden" ? 3 : 0
                model: [
                    { label: "Сверху", value: "above" },
                    { label: "Слева", value: "left" },
                    { label: "Справа", value: "right" },
                    { label: "Скрыть", value: "hidden" }
                ]
            }

            Label {
                text: "Выравнивание подписи"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: labelAlignBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelLabelAlign = currentValue
                currentIndex: page.cfg_panelLabelAlign === "left" ? 0
                    : page.cfg_panelLabelAlign === "right" ? 2 : 1
                model: [
                    { label: "Слева", value: "left" },
                    { label: "По центру", value: "center" },
                    { label: "Справа", value: "right" }
                ]
            }

            Label {
                text: "Название лимита"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: windowLabelPositionBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelWindowLabelPosition = currentValue
                currentIndex: page.cfg_panelWindowLabelPosition === "left" ? 1
                    : page.cfg_panelWindowLabelPosition === "right" ? 2
                    : page.cfg_panelWindowLabelPosition === "below" ? 3
                    : page.cfg_panelWindowLabelPosition === "hidden" ? 4 : 0
                model: [
                    { label: "Сверху", value: "above" },
                    { label: "Слева", value: "left" },
                    { label: "Справа", value: "right" },
                    { label: "Снизу", value: "below" },
                    { label: "Скрыть", value: "hidden" }
                ]
            }

            Label {
                text: "Выравнивание названия"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: windowLabelAlignBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelWindowLabelAlign = currentValue
                currentIndex: page.cfg_panelWindowLabelAlign === "left" ? 0
                    : page.cfg_panelWindowLabelAlign === "right" ? 2 : 1
                model: [
                    { label: "Слева", value: "left" },
                    { label: "По центру", value: "center" },
                    { label: "Справа", value: "right" }
                ]
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Подписи лимитов в панели"
            font.weight: Font.DemiBold
            Layout.topMargin: 8
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: "Пустое поле означает имя провайдера. Подписи относятся только к панели."
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "OpenCode"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            RowLayout {
                spacing: 8
                CheckBox {
                    text: "Показывать"
                    checked: page.displayValue("opencode-go", "panelWindowLabels")
                    onClicked: page.updateDisplay("opencode-go", "panelWindowLabels", checked)
                }
                TextField {
                    Layout.preferredWidth: 72
                    placeholderText: page.windowDefaultLabel("rolling")
                    text: page.windowLabelValue("opencode-go", "rolling")
                    onTextEdited: page.updateWindowLabel("opencode-go", "rolling", text)
                }
                TextField {
                    Layout.preferredWidth: 72
                    placeholderText: page.windowDefaultLabel("weekly")
                    text: page.windowLabelValue("opencode-go", "weekly")
                    onTextEdited: page.updateWindowLabel("opencode-go", "weekly", text)
                }
                TextField {
                    Layout.preferredWidth: 72
                    placeholderText: page.windowDefaultLabel("monthly")
                    text: page.windowLabelValue("opencode-go", "monthly")
                    onTextEdited: page.updateWindowLabel("opencode-go", "monthly", text)
                }
            }

            Label {
                text: "ChatGPT"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            RowLayout {
                spacing: 8
                CheckBox {
                    text: "Показывать"
                    checked: page.displayValue("openai", "panelWindowLabels")
                    onClicked: page.updateDisplay("openai", "panelWindowLabels", checked)
                }
                TextField {
                    Layout.preferredWidth: 72
                    placeholderText: page.windowDefaultLabel("rolling")
                    text: page.windowLabelValue("openai", "rolling")
                    onTextEdited: page.updateWindowLabel("openai", "rolling", text)
                }
                TextField {
                    Layout.preferredWidth: 72
                    placeholderText: page.windowDefaultLabel("weekly")
                    text: page.windowLabelValue("openai", "weekly")
                    onTextEdited: page.updateWindowLabel("openai", "weekly", text)
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт подписи, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelCaptionSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт названия лимита, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelWindowSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт лимита, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelValueSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт сброса, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelResetSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Масштаб, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelScaleSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Отступ, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelPaddingSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 20
                    value: 4
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Полоска, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelBarHeightSpin
                    Layout.fillWidth: true
                    from: 1
                    to: 8
                    value: 3
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Толщина процента"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelComboBox {
                    id: valueWeightBox
                    Layout.fillWidth: true
                    textRole: "label"
                    valueRole: "value"
                onActivated: page.cfg_panelValueWeight = currentValue
                currentIndex: page.weightIndex(page.cfg_panelValueWeight, 2)
                    model: page.weightModel
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Толщина подписи"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelComboBox {
                    id: captionWeightBox
                    Layout.fillWidth: true
                    textRole: "label"
                    valueRole: "value"
                onActivated: page.cfg_panelCaptionWeight = currentValue
                currentIndex: page.weightIndex(page.cfg_panelCaptionWeight, 1)
                    model: page.weightModel
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Фон, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: backgroundSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 30
                    stepSize: 2
                    value: 6
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Яркость цветов, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: brightnessSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 150
                    stepSize: 5
                    value: 100
                }
            }
            CheckBox {
                id: monochromeCheck
                text: "Монохром"
                Layout.alignment: Qt.AlignBottom
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Окно"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Масштаб текста, %"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: popupScaleSpin
                Layout.preferredWidth: 110
                from: 50
                to: 200
                stepSize: 5
                    value: 100
                }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт заголовка, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupTitleSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт провайдера, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupProviderSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт названия лимита, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupWindowSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт значения, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupValueSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт сброса, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupResetSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Шрифт обновлено, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: popupUpdatedSizeSpin
                    Layout.fillWidth: true
                    from: 50
                    to: 200
                    stepSize: 5
                    value: 100
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Отступ, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowPaddingSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 30
                    value: 10
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Интервал строк, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowSpacingSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 20
                    value: 6
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Полоска, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowBarHeightSpin
                    Layout.fillWidth: true
                    from: 1
                    to: 10
                    value: 5
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Между провайдерами, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowSectionSpacingSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 30
                    value: 10
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Высота строки, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowCardHeightSpin
                    Layout.fillWidth: true
                    from: 40
                    to: 120
                    stepSize: 5
                    value: 60
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Скругление, px"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: windowCardRadiusSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 24
                    value: 12
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Толщина процента"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelComboBox {
                    id: windowValueWeightBox
                    Layout.fillWidth: true
                    textRole: "label"
                    valueRole: "value"
                onActivated: page.cfg_windowValueWeight = currentValue
                currentIndex: page.weightIndex(page.cfg_windowValueWeight, 3)
                    model: page.weightModel
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Толщина заголовка"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelComboBox {
                    id: windowTitleWeightBox
                    Layout.fillWidth: true
                    textRole: "label"
                    valueRole: "value"
                onActivated: page.cfg_windowTitleWeight = currentValue
                currentIndex: page.weightIndex(page.cfg_windowTitleWeight, 1)
                    model: page.weightModel
                }
            }
            CheckBox {
                id: windowSeparatorCheck
                text: "Линия между провайдерами"
                Layout.alignment: Qt.AlignBottom
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Сброс"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            CheckBox {
                id: resetDateCheck
                text: "Дата и время"
            }
            CheckBox {
                id: resetCountdownCheck
                text: "Сколько осталось"
            }
            Item { Layout.fillWidth: true }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Формат до сброса"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: resetFormatBox
                Layout.preferredWidth: 260
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_resetFormat = currentValue
                model: page.timeFormatModel
                currentIndex: page.formatIndex(page.cfg_resetFormat)
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Время"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: "Время обновления"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: updatedBox
                Layout.preferredWidth: 200
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_updatedMode = currentValue
                currentIndex: page.cfg_updatedMode === "relative" ? 1 : page.cfg_updatedMode === "both" ? 2 : 0
                model: [
                    { label: "Время (16:10)", value: "time" },
                    { label: "Относительное", value: "relative" },
                    { label: "Оба", value: "both" }
                ]
            }

            Label {
                text: "Единицы"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: unitsBox
                Layout.preferredWidth: 200
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_relativeUnits = currentValue
                currentIndex: page.cfg_relativeUnits === "en" ? 1 : 0
                model: [
                    { label: "Русские (д, ч, м, с)", value: "ru" },
                    { label: "Латинские (d, h, m, s)", value: "en" }
                ]
            }

            Label {
                text: "Формат обновлено"
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: updatedFormatBox
                Layout.preferredWidth: 260
                enabled: page.cfg_updatedMode !== "time"
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_updatedFormat = currentValue
                model: page.timeFormatModel
                currentIndex: page.formatIndex(page.cfg_updatedFormat)
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Цвета"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Жёлтый ниже, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: warnSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    stepSize: 5
                    value: 50
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: "Красный ниже, %"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: lowSpin
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    stepSize: 5
                    value: 20
                }
            }
            Item { Layout.fillWidth: true }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: "Шрифт"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        NoWheelComboBox {
            id: fontBox
            Layout.preferredWidth: 240
            textRole: "label"
            valueRole: "value"
                onActivated: page.cfg_fontChoice = currentValue
                currentIndex: page.fontIndex(page.cfg_fontChoice)
            model: [
                { label: "Adwaita Sans", value: "Adwaita Sans" },
                { label: "Noto Sans", value: "Noto Sans" },
                { label: "Fira Sans", value: "Fira Sans" },
                { label: "Системный", value: "System" }
            ]
        }

        Item {
            Layout.preferredHeight: 8
        }
    }
}
