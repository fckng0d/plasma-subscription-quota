import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasma5support as P5Support

import "translations-ru.js" as Translations

KCM.SimpleKCM {
    id: page

    function tr(message, context) {
        if (cfg_uiLanguage === "en") return message;
        if (cfg_uiLanguage === "ru") {
            var key = context ? context + "\u0004" + message : message;
            return Translations.table[key] || message;
        }
        return context ? i18nc(context, message) : i18n(message);
    }

    function trf(message, value, context) {
        if (cfg_uiLanguage === "en") return message.replace("%1", value);
        if (cfg_uiLanguage === "ru") {
            var key = context ? context + "\u0004" + message : message;
            return (Translations.table[key] || message).replace("%1", value);
        }
        return context ? i18nc(context, message, value) : i18n(message, value);
    }

    property string cfg_panelMode: "all"
    property string cfg_panelIds: ""
    property string cfg_windowMode: "all"
    property string cfg_windowIds: ""
    property string cfg_connectionLabels: "{}"
    property string cfg_providerDisplay: ""
    property string cfg_providerOrder: "opencode-go,openai"
    property string cfg_uiLanguage: "auto"
    property alias cfg_refreshHidden: hiddenCheck.checked
    property alias cfg_autoRefresh: autoRefreshCheck.checked
    property alias cfg_providerRefresh: providerRefreshCheck.checked
    property alias cfg_showPanel: showPanelCheck.checked
    property string cfg_panelMetricLayout: "inline"
    property string cfg_panelBarScope: "block"
    property string cfg_panelLabelPosition: "left"
    property string cfg_panelLabelAlign: "center"
    property string cfg_panelIconPosition: "left"
    property alias cfg_panelIconPadding: panelIconPaddingSpin.value
    property alias cfg_panelProviderSpacing: panelProviderSpacingSpin.value
    property alias cfg_panelProviderSeparator: panelProviderSeparatorCheck.checked
    property alias cfg_panelSeparatorWidth: panelSeparatorWidthSpin.value
    property alias cfg_panelSeparatorHeight: panelSeparatorHeightSpin.value
    property string cfg_panelWindowLabelPosition: "left"
    property string cfg_panelWindowLabelAlign: "center"
    property alias cfg_panelCaptionScale: panelCaptionSizeSpin.value
    property alias cfg_panelWindowScale: panelWindowSizeSpin.value
    property alias cfg_panelValueScale: panelValueSizeSpin.value
    property alias cfg_panelResetScale: panelResetSizeSpin.value
    property alias cfg_panelIconScale: panelIconSizeSpin.value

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
    property alias cfg_popupIconScale: popupIconSizeSpin.value
    property alias cfg_popupIconPadding: popupIconPaddingSpin.value

    property alias cfg_showResetDate: resetDateCheck.checked
    property alias cfg_showResetCountdown: resetCountdownCheck.checked

    property string cfg_updatedMode: "time"
    property string cfg_percentMode: "left"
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
    property string keyTargetId: ""
    property string keyTargetLabel: ""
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
            "panelIcon": true,
            "panelLabel": "",
            "notifyLow": false,
            "notifyLowPercent": 20,
            "notifyReset": false,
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
            "panelIcon": true,
            "panelLabel": "",
            "notifyLow": false,
            "notifyLowPercent": 20,
            "notifyReset": false,
        }
    })

    readonly property var timeFormatModel: [
        { label: page.tr("Full (d h m s)"), value: "full" },
        { label: page.tr("No seconds (d h m)"), value: "short" },
        { label: page.tr("Days and hours (d h)"), value: "dh" },
        { label: page.tr("Hours and minutes (h m)"), value: "hm" },
        { label: page.tr("Two largest units"), value: "compact" },
        { label: page.tr("Largest unit only"), value: "largest" },
        { label: page.tr("Short (1.5d)"), value: "decimal" },
        { label: page.tr("Hours:minutes:seconds"), value: "clock" },
        { label: page.tr("Hours:minutes"), value: "clockHM" },
        { label: page.tr("Total minutes"), value: "minutes" },
        { label: page.tr("Total hours"), value: "hours" }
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
        { label: page.tr("Thin"), value: "Normal" },
        { label: page.tr("Medium"), value: "Medium" },
        { label: page.tr("DemiBold"), value: "DemiBold" },
        { label: page.tr("Bold"), value: "Bold" },
        { label: page.tr("Black"), value: "Black" }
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

    function scriptStatusText(text) {
        var value = String(text || "");
        if (value.indexOf("label and key are required") !== -1) return page.tr("Name and key are required");
        if (value.indexOf("unsupported provider") !== -1) return page.tr("Unsupported provider");
        if (value.indexOf("connection not found") !== -1) return page.tr("Connection not found");
        if (value.indexOf("does not use an API key") !== -1) return page.tr("This connection does not use an API key");
        if (value.indexOf("key is required") !== -1) return page.tr("Key is required");
        if (value.indexOf("sign-in timed out") !== -1) return page.tr("Sign-in timed out");
        if (value.indexOf("sign-in cancelled") !== -1) return page.tr("Sign-in cancelled");
        if (value.indexOf("could not exchange the code for tokens") !== -1) return page.tr("Could not exchange the sign-in code");
        if (value.indexOf("server did not return access/refresh tokens") !== -1) return page.tr("The server did not return tokens");
        if (value.indexOf("are busy") !== -1) return page.tr("Sign-in ports are busy");
        if (value.indexOf("Could not open the browser") !== -1) return page.tr("Could not open the browser");
        return page.tr("Operation failed");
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

    function notifyThreshold(provider) {
        var value = Number(page.displayValue(provider, "notifyLowPercent"));
        return isNaN(value) ? 20 : Math.max(1, Math.min(100, value));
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

    function providerIcon(provider) {
        if (provider === "openai") return "ProviderIcon-codex.svg";
        if (provider === "opencode-go") return "ProviderIcon-opencode.svg";
        return "";
    }

    function windowDefaultLabel(key) {
        if (key === "rolling") return page.tr("5h");
        if (key === "weekly") return page.tr("Week", "short");
        if (key === "monthly") return page.tr("Month", "short");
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
        page.connectionStatus = page.tr("Saving interval...");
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
            if (rows.length === 0) page.connectionStatus = page.tr("No connections");
        } catch (error) {
            page.connectionStatus = page.tr("Could not read the connection list");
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
            var isLogin = source.indexOf("chatgpt-login") !== -1;
            var isKeyUpdate = source.indexOf(" set-key ") !== -1;
            if (source.indexOf(" list") !== -1) {
                page.parseConnections(stdout);
            } else {
                page.connectionStatus = stderr !== ""
                    ? page.scriptStatusText(stderr)
                    : (isLogin ? page.tr("Signed in")
                        : (isKeyUpdate ? page.tr("Key updated") : page.tr("Saved")));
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
            text: page.tr("Apply saves display, appearance and refresh mode. Connections, their labels and polling intervals are saved immediately.")
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Interface")
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 4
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
                text: page.tr("Language")
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: uiLanguageBox
                Layout.preferredWidth: 280
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_uiLanguage = currentValue
                model: [
                    { label: page.tr("Auto"), value: "auto" },
                    { label: page.tr("Russian"), value: "ru" },
                    { label: page.tr("English"), value: "en" }
                ]
                currentIndex: page.cfg_uiLanguage === "ru" ? 1
                    : page.cfg_uiLanguage === "en" ? 2 : 0
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            visible: page.cfg_uiLanguage === "auto"
            text: page.tr("Auto follows the system language.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Connections")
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
            text: page.tr("Choose where to show each connection. The display name is applied with Apply.")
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

                    ProviderIconImage {
                        iconFile: page.providerIcon(modelData.provider)
                        visible: iconFile !== ""
                        implicitWidth: 16
                        implicitHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                    }
                    Label {
                        Layout.minimumWidth: 84
                        text: modelData.provider === "openai" ? "ChatGPT" : "OpenCode"
                    }
                    TextField {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 120
                        Layout.maximumWidth: 220
                        placeholderText: page.tr("Display name")
                        text: page.connectionLabelValue(modelData)
                        onTextEdited: page.setConnectionLabel(modelData, text)
                        onEditingFinished: page.setConnectionLabel(modelData, text)
                    }
                    CheckBox {
                        text: page.tr("Panel")
                        checked: page.included("panel", modelData.id)
                        onClicked: page.toggle("panel", modelData.id, checked)
                    }
                    CheckBox {
                        text: page.tr("Popup")
                        checked: page.included("window", modelData.id)
                        onClicked: page.toggle("window", modelData.id, checked)
                    }
                    Button {
                        text: page.tr("Key")
                        visible: modelData.provider === "opencode-go"
                        onClicked: {
                            page.keyTargetId = modelData.id;
                            page.keyTargetLabel = page.connectionLabelValue(modelData);
                            keyField.text = "";
                            keyDialog.open();
                        }
                    }
                    Button {
                        text: page.tr("Remove")
                        onClicked: {
                            page.connectionStatus = page.tr("Removing...");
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
                text: page.tr("Add connection")
                onClicked: addProviderMenu.open()
            }
            Menu {
                id: addProviderMenu
                MenuItem {
                    text: page.tr("OpenCode · key")
                    onTriggered: {
                        page.addMode = "opencode-go";
                        connLabelField.text = "OpenCode Go";
                    }
                }
                MenuItem {
                    text: page.tr("ChatGPT · browser sign-in")
                    onTriggered: {
                        page.connectionStatus = page.tr("Waiting for browser sign-in...");
                        connRunner.connectSource("python3 " + page.shq(page.loginPath));
                    }
                }
            }
            Button {
                text: page.tr("Reload list")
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
                text: page.tr("Name")
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            TextField {
                id: connLabelField
                Layout.fillWidth: true
                Layout.maximumWidth: 320
                placeholderText: page.tr("For example, OpenCode Console")
            }

            Label {
                text: page.tr("OpenCode key")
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
                text: page.tr("Add OpenCode")
                onClicked: {
                    if (connLabelField.text.trim() === "" || connKeyField.text.trim() === "") {
                        page.connectionStatus = page.tr("Name and key are required");
                        return;
                    }
                    page.connectionStatus = page.tr("Saving...");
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
            text: page.tr("OpenCode needs an oc_sk_... key from OpenCode Console. ChatGPT signs in through the browser.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Refresh")
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        CheckBox {
            id: autoRefreshCheck
            text: page.tr("Refresh data automatically")
        }
        Label {
            visible: !autoRefreshCheck.checked
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: page.tr("Data will not refresh by itself. The Refresh button in the popup still works and the popup shows a notice.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }
        Label {
            visible: !autoRefreshCheck.checked
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: page.tr("History is recorded when quota data is fetched. With auto-refresh off, press Refresh to add samples.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        CheckBox {
            id: hiddenCheck
            enabled: autoRefreshCheck.checked
            text: page.tr("Refresh hidden subscriptions in the background")
        }

        CheckBox {
            id: providerRefreshCheck
            text: page.tr("Show per-provider refresh buttons")
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Providers")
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
                text: page.tr("Display order")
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
                    { label: page.tr("OpenCode, then ChatGPT"), value: "opencode-go,openai" },
                    { label: page.tr("ChatGPT, then OpenCode"), value: "openai,opencode-go" }
                ]
                currentIndex: page.cfg_providerOrder === "openai,opencode-go" ? 1 : 0
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: page.tr("Per provider: how often to poll, what to show in the panel and which limits to show in the popup. The interval is saved immediately.")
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
                    text: page.tr("Go subscription")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: 10
                    rowSpacing: 8

                    Label {
                        text: page.tr("Poll, minutes")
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
                        text: page.tr("Panel limits")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("5 hours")
                            checked: page.panelWindowChecked("opencode-go", "rolling")
                            onClicked: page.togglePanelWindow("opencode-go", "rolling", checked)
                        }
                        CheckBox {
                            text: page.tr("Week")
                            checked: page.panelWindowChecked("opencode-go", "weekly")
                            onClicked: page.togglePanelWindow("opencode-go", "weekly", checked)
                        }
                        CheckBox {
                            text: page.tr("Month")
                            checked: page.panelWindowChecked("opencode-go", "monthly")
                            onClicked: page.togglePanelWindow("opencode-go", "monthly", checked)
                        }
                    }
                    Label {
                        text: page.tr("Panel title")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    TextField {
                        Layout.preferredWidth: 180
                        placeholderText: page.tr("Provider default")
                        text: page.displayValue("opencode-go", "panelLabel")
                        onTextEdited: page.updateDisplay("opencode-go", "panelLabel", text)
                        onEditingFinished: page.updateDisplay("opencode-go", "panelLabel", text)
                    }

                    Label {
                        text: page.tr("Panel elements")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("Icon")
                            checked: page.displayValue("opencode-go", "panelIcon") === true
                            onClicked: page.updateDisplay("opencode-go", "panelIcon", checked)
                        }
                        CheckBox {
                            text: page.tr("Label")
                            checked: page.displayValue("opencode-go", "panelCaption")
                            onClicked: page.updateDisplay("opencode-go", "panelCaption", checked)
                        }
                        CheckBox {
                            text: page.tr("Bar")
                            checked: page.displayValue("opencode-go", "panelBar")
                            onClicked: page.updateDisplay("opencode-go", "panelBar", checked)
                        }
                        CheckBox {
                            text: page.tr("Reset")
                            checked: page.displayValue("opencode-go", "panelReset")
                            onClicked: page.updateDisplay("opencode-go", "panelReset", checked)
                        }
                    }

                    Label {
                        text: page.tr("In popup")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("5 hours")
                            checked: page.windowChecked("opencode-go", "rolling")
                            onClicked: page.toggleWindow("opencode-go", "rolling", checked)
                        }
                        CheckBox {
                            text: page.tr("Week")
                            checked: page.windowChecked("opencode-go", "weekly")
                            onClicked: page.toggleWindow("opencode-go", "weekly", checked)
                        }
                        CheckBox {
                            text: page.tr("Month")
                            checked: page.windowChecked("opencode-go", "monthly")
                            onClicked: page.toggleWindow("opencode-go", "monthly", checked)
                        }
                    }

                    Label {
                        text: page.tr("Notifications")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            id: opencodeNotifyLow
                            text: page.tr("Low quota")
                            checked: page.displayValue("opencode-go", "notifyLow") === true
                            onClicked: page.updateDisplay("opencode-go", "notifyLow", checked)
                        }
                        NoWheelSpinBox {
                            Layout.preferredWidth: 90
                            from: 1
                            to: 100
                            value: page.notifyThreshold("opencode-go")
                            enabled: opencodeNotifyLow.checked
                            textFromValue: function (value) { return value + "%"; }
                            onValueModified: page.updateDisplay("opencode-go", "notifyLowPercent", value)
                        }
                        CheckBox {
                            text: page.tr("Reset")
                            checked: page.displayValue("opencode-go", "notifyReset") === true
                            onClicked: page.updateDisplay("opencode-go", "notifyReset", checked)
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
                        text: page.tr("Poll, minutes")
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
                        text: page.tr("Panel limits")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("5 hours")
                            checked: page.panelWindowChecked("openai", "rolling")
                            onClicked: page.togglePanelWindow("openai", "rolling", checked)
                        }
                        CheckBox {
                            text: page.tr("Week")
                            checked: page.panelWindowChecked("openai", "weekly")
                            onClicked: page.togglePanelWindow("openai", "weekly", checked)
                        }
                    }
                    Label {
                        text: page.tr("Panel title")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    TextField {
                        Layout.preferredWidth: 180
                        placeholderText: page.tr("Provider default")
                        text: page.displayValue("openai", "panelLabel")
                        onTextEdited: page.updateDisplay("openai", "panelLabel", text)
                        onEditingFinished: page.updateDisplay("openai", "panelLabel", text)
                    }

                    Label {
                        text: page.tr("Panel elements")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("Icon")
                            checked: page.displayValue("openai", "panelIcon") === true
                            onClicked: page.updateDisplay("openai", "panelIcon", checked)
                        }
                        CheckBox {
                            text: page.tr("Label")
                            checked: page.displayValue("openai", "panelCaption")
                            onClicked: page.updateDisplay("openai", "panelCaption", checked)
                        }
                        CheckBox {
                            text: page.tr("Bar")
                            checked: page.displayValue("openai", "panelBar")
                            onClicked: page.updateDisplay("openai", "panelBar", checked)
                        }
                        CheckBox {
                            text: page.tr("Reset")
                            checked: page.displayValue("openai", "panelReset")
                            onClicked: page.updateDisplay("openai", "panelReset", checked)
                        }
                    }

                    Label {
                        text: page.tr("In popup")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            text: page.tr("5 hours")
                            checked: page.windowChecked("openai", "rolling")
                            onClicked: page.toggleWindow("openai", "rolling", checked)
                        }
                        CheckBox {
                            text: page.tr("Week")
                            checked: page.windowChecked("openai", "weekly")
                            onClicked: page.toggleWindow("openai", "weekly", checked)
                        }
                    }

                    Label {
                        text: page.tr("Notifications")
                        Layout.preferredWidth: 150
                        horizontalAlignment: Text.AlignRight
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                    RowLayout {
                        spacing: 10
                        CheckBox {
                            id: chatgptNotifyLow
                            text: page.tr("Low quota")
                            checked: page.displayValue("openai", "notifyLow") === true
                            onClicked: page.updateDisplay("openai", "notifyLow", checked)
                        }
                        NoWheelSpinBox {
                            Layout.preferredWidth: 90
                            from: 1
                            to: 100
                            value: page.notifyThreshold("openai")
                            enabled: chatgptNotifyLow.checked
                            textFromValue: function (value) { return value + "%"; }
                            onValueModified: page.updateDisplay("openai", "notifyLowPercent", value)
                        }
                        CheckBox {
                            text: page.tr("Reset")
                            checked: page.displayValue("openai", "notifyReset") === true
                            onClicked: page.updateDisplay("openai", "notifyReset", checked)
                        }
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Values")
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
                text: page.tr("Show")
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
                    { label: page.tr("Remaining"), value: "left" },
                    { label: page.tr("Used"), value: "used" }
                ]
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Panel")
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.topMargin: 10
        }
        Kirigami.Separator {
            Layout.fillWidth: true
        }

        CheckBox {
            id: showPanelCheck
            text: page.tr("Show limits in the panel")
        }
        Label {
            visible: !showPanelCheck.checked
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: page.tr("When off, the panel shows only the icon. Clicking still opens the popup.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: page.tr("Limit layout")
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
                    { label: page.tr("Value above bar"), value: "stack" },
                    { label: page.tr("Value and bar inline"), value: "inline" },
                    { label: page.tr("Value, bar on the right"), value: "value_bar" },
                    { label: page.tr("Bar, value on the right"), value: "bar_value" },
                    { label: page.tr("Value only"), value: "value_only" }
                ]
            }

            Label {
                text: page.tr("Bar width")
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
                    { label: page.tr("Fit value width"), value: "value" },
                    { label: page.tr("Fit block width"), value: "block" }
                ]
            }

            Label {
                text: page.tr("Provider label")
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
                    { label: page.tr("Above"), value: "above" },
                    { label: page.tr("Left"), value: "left" },
                    { label: page.tr("Right"), value: "right" },
                    { label: page.tr("Hidden"), value: "hidden" }
                ]
            }

            Label {
                text: page.tr("Icon position")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelComboBox {
                id: iconPositionBox
                Layout.preferredWidth: 240
                textRole: "label"
                valueRole: "value"
                onActivated: page.cfg_panelIconPosition = currentValue
                currentIndex: page.cfg_panelIconPosition === "left" ? 1
                    : page.cfg_panelIconPosition === "right" ? 2
                    : page.cfg_panelIconPosition === "hidden" ? 3 : 0
                model: [
                    { label: page.tr("Above"), value: "above" },
                    { label: page.tr("Left"), value: "left" },
                    { label: page.tr("Right"), value: "right" },
                    { label: page.tr("Hidden"), value: "hidden" }
                ]
            }

            Label {
                text: page.tr("Icon padding, px")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: panelIconPaddingSpin
                Layout.preferredWidth: 110
                from: 0
                to: 20
                value: 4
            }

            Label {
                text: page.tr("Provider spacing, px")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: panelProviderSpacingSpin
                Layout.preferredWidth: 110
                from: 0
                to: 40
                value: 10
            }

            Label {
                text: page.tr("Line between providers")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            CheckBox {
                id: panelProviderSeparatorCheck
                text: page.tr("Show")
            }

            Label {
                text: page.tr("Separator width, px")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: panelSeparatorWidthSpin
                Layout.preferredWidth: 110
                from: 1
                to: 40
                value: 1
            }

            Label {
                text: page.tr("Separator height, %")
                Layout.preferredWidth: 190
                horizontalAlignment: Text.AlignRight
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: panelSeparatorHeightSpin
                Layout.preferredWidth: 110
                from: 10
                to: 100
                stepSize: 5
                value: 60
            }

            Label {
                text: page.tr("Label alignment")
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
                    { label: page.tr("Left"), value: "left" },
                    { label: page.tr("Center"), value: "center" },
                    { label: page.tr("Right"), value: "right" }
                ]
            }

            Label {
                text: page.tr("Limit name")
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
                    { label: page.tr("Above"), value: "above" },
                    { label: page.tr("Left"), value: "left" },
                    { label: page.tr("Right"), value: "right" },
                    { label: page.tr("Below"), value: "below" },
                    { label: page.tr("Hidden"), value: "hidden" }
                ]
            }

            Label {
                text: page.tr("Name alignment")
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
                    { label: page.tr("Left"), value: "left" },
                    { label: page.tr("Center"), value: "center" },
                    { label: page.tr("Right"), value: "right" }
                ]
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Panel limit labels")
            font.weight: Font.DemiBold
            Layout.topMargin: 8
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            wrapMode: Text.WordWrap
            text: page.tr("An empty field means the provider name. Labels apply to the panel only.")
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
                    text: page.tr("Show")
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
                    text: page.tr("Show")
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
                    text: page.tr("Label font, %")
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
                    text: page.tr("Limit name font, %")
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
                    text: page.tr("Limit font, %")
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
                    text: page.tr("Reset font, %")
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
            ColumnLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 170
                spacing: 2
                Label {
                    text: page.tr("Icon size, %")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                }
                NoWheelSpinBox {
                    id: panelIconSizeSpin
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
                    text: page.tr("Scale, %")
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
                    text: page.tr("Edge padding, px")
                    wrapMode: Text.Wrap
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
                    text: page.tr("Bar, px")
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
                    text: page.tr("Value weight")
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
                    text: page.tr("Label weight")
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
                    text: page.tr("Background, %")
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
                    text: page.tr("Color brightness, %")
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
                text: page.tr("Monochrome")
                Layout.alignment: Qt.AlignBottom
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Popup")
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
                text: page.tr("Text scale, %")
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

            Label {
                text: page.tr("Icon size, %")
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: popupIconSizeSpin
                Layout.preferredWidth: 110
                from: 50
                to: 200
                stepSize: 5
                value: 100
            }

            Label {
                text: page.tr("Icon padding, px")
                Layout.preferredWidth: 150
                horizontalAlignment: Text.AlignRight
                font: Kirigami.Theme.smallFont
                opacity: 0.7
            }
            NoWheelSpinBox {
                id: popupIconPaddingSpin
                Layout.preferredWidth: 110
                from: 0
                to: 20
                value: 6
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
                    text: page.tr("Title font, %")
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
                    text: page.tr("Provider font, %")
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
                    text: page.tr("Limit name font, %")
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
                    text: page.tr("Value font, %")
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
                    text: page.tr("Reset font, %")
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
                    text: page.tr("Updated font, %")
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
                    text: page.tr("Edge padding, px")
                    wrapMode: Text.Wrap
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
                    text: page.tr("Row spacing, px")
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
                    text: page.tr("Bar, px")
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
                    text: page.tr("Between providers, px")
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
                    text: page.tr("Row height, px")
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
                    text: page.tr("Corner radius, px")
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
                    text: page.tr("Value weight")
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
                    text: page.tr("Title weight")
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
                text: page.tr("Line between providers")
                Layout.alignment: Qt.AlignBottom
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: page.tr("Reset")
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
                text: page.tr("Date and time")
            }
            CheckBox {
                id: resetCountdownCheck
                text: page.tr("Time left")
            }
            Item { Layout.fillWidth: true }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            Label {
                text: page.tr("Reset format")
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
            text: page.tr("Time")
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
                text: page.tr("Updated time")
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
                    { label: page.tr("Time (16:10)"), value: "time" },
                    { label: page.tr("Relative"), value: "relative" },
                    { label: page.tr("Both"), value: "both" }
                ]
            }

            Label {
                text: page.tr("Updated format")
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
            text: page.tr("Colors")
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
                    text: page.tr("Yellow below, %")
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
                    text: page.tr("Red below, %")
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
            text: page.tr("Font")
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
                { label: page.tr("System"), value: "System" }
            ]
        }

        Item {
            Layout.preferredHeight: 8
        }
    }

    Kirigami.Dialog {
        id: keyDialog
        title: page.tr("Change OpenCode key")
        preferredWidth: Kirigami.Units.gridUnit * 24
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: page.trf("New key for %1", page.keyTargetLabel)
            }

            TextField {
                id: keyField
                Layout.fillWidth: true
                placeholderText: "oc_sk_..."
                echoMode: TextInput.Password
            }
        }

        onAccepted: {
            if (keyField.text.trim() === "") {
                page.connectionStatus = page.tr("Key is required");
                return;
            }
            page.connectionStatus = page.tr("Saving...");
            connRunner.connectSource(
                "python3 " + page.shq(page.connectionsPath) + " set-key --id "
                + page.shq(page.keyTargetId) + " --key " + page.shq(keyField.text));
            keyDialog.close();
        }
        onRejected: keyDialog.close()
    }
}
