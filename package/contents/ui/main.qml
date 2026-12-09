import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

import "translations-ru.js" as Translations

PlasmoidItem {
    id: root

    readonly property string uiLanguage: Plasmoid.configuration.uiLanguage || "auto"
    readonly property string effectiveLanguage: {
        if (uiLanguage === "ru" || uiLanguage === "en") return uiLanguage;
        var name = String(Qt.locale().name || "");
        return name.indexOf("ru") === 0 ? "ru" : "en";
    }

    function tr(message, context) {
        if (uiLanguage === "en") return message;
        if (uiLanguage === "ru") {
            var key = context ? context + "\u0004" + message : message;
            return Translations.table[key] || message;
        }
        return context ? i18nc(context, message) : i18n(message);
    }

    function trf(message, value, context) {
        if (uiLanguage === "en") return message.replace("%1", value);
        if (uiLanguage === "ru") {
            var key = context ? context + "\u0004" + message : message;
            return (Translations.table[key] || message).replace("%1", value);
        }
        return context ? i18nc(context, message, value) : i18n(message, value);
    }

    function scriptErrorText(item) {
        if (!item) return "";
        var code = String(item.error_code || "");
        var param = item.error_param !== undefined && item.error_param !== null
            ? String(item.error_param) : "";
        if (code === "no_network") return root.tr("No network connection");
        if (code === "missing_key") return root.tr("The connection has no key");
        if (code === "missing_credentials") return root.tr("ChatGPT is not connected. Sign in through the browser.");
        if (code === "auth_refresh_failed") return root.tr("Could not refresh the ChatGPT session. Sign in again.");
        if (code === "auth_rejected") return root.trf("Key rejected (HTTP %1)", param);
        if (code === "rate_limit") return root.tr("Too many requests (HTTP 429)");
        if (code === "invalid_response") return root.tr("Invalid response from the provider");
        if (code === "unsupported_provider") return root.trf("Provider %1 is not supported", param);
        if (code === "no_connection") return root.tr("No connection to the provider");
        if (code === "http_error") return root.trf("HTTP error %1", param);
        if (code === "timeout") return root.tr("Request timed out");
        if (code === "no_connections") return root.tr("No enabled connections");
        if (code === "process_error") return root.trf("Process exited with code %1", param);
        return item.error || root.tr("Unknown error");
    }

    function signInErrorText(text) {
        var value = String(text || "");
        if (value.indexOf("sign-in timed out") !== -1) return root.tr("Sign-in timed out");
        if (value.indexOf("sign-in cancelled") !== -1) return root.tr("Sign-in cancelled");
        if (value.indexOf("could not exchange the code for tokens") !== -1) return root.tr("Could not exchange the sign-in code");
        if (value.indexOf("server did not return access/refresh tokens") !== -1) return root.tr("The server did not return tokens");
        if (value.indexOf("are busy") !== -1) return root.tr("Sign-in ports are busy");
        if (value.indexOf("Could not open the browser") !== -1) return root.tr("Could not open the browser");
        return root.tr("Sign-in failed");
    }

    function startChatGptLogin() {
        if (loginRunner.connectedSources.length > 0) return;
        root.loginBusy = true;
        root.loginError = "";
        loginRunner.connectSource("python3 " + shq(root.loginPath));
    }

    function notificationBody(connection, key, window) {
        return root.connectionLabel(connection) + " · " + root.windowTitle(key)
            + ": " + root.trf("%1% left", window.left);
    }

    function sendNotification(title, body) {
        var command = "notify-send -a " + shq("Subscription Quota") + " -i speedometer "
            + shq(title) + " " + shq(body);
        notifyRunner.connectSource(command);
    }

    function checkNotifications() {
        if (!data || !data.connections) return;
        var firstRun = !root.notificationsPrimed;
        for (var i = 0; i < data.connections.length; i++) {
            var connection = data.connections[i];
            if (!connection.windows) continue;
            var settings = providerConfig(connection.provider);
            var keys = Object.keys(connection.windows);
            for (var j = 0; j < keys.length; j++) {
                var key = keys[j];
                var window = connection.windows[key];
                if (!window) continue;
                if (settings.notifyLow && window.left >= 0) {
                    var lowKey = "low:" + connection.id + ":" + key;
                    if (window.left <= settings.notifyLowPercent) {
                        if (!root.notifiedKeys[lowKey]) {
                            root.notifiedKeys[lowKey] = true;
                            if (!firstRun) {
                                root.sendNotification(root.tr("Low quota"),
                                    root.notificationBody(connection, key, window));
                            }
                        }
                    } else if (root.notifiedKeys[lowKey]) {
                        delete root.notifiedKeys[lowKey];
                    }
                }
                var resetKey = "reset:" + connection.id + ":" + key;
                var nextReset = window.resets_at || "";
                var previousReset = root.lastResetTimes[resetKey] || "";
                if (!firstRun && settings.notifyReset && previousReset && nextReset && previousReset !== nextReset) {
                    var previousMs = new Date(previousReset).getTime();
                    var nextMs = new Date(nextReset).getTime();
                    if (!isNaN(previousMs) && !isNaN(nextMs)
                            && previousMs <= root.nowMs && nextMs > root.nowMs) {
                        root.sendNotification(root.tr("Quota reset"),
                            root.connectionLabel(connection) + " · " + root.windowTitle(key));
                    }
                }
                root.lastResetTimes[resetKey] = nextReset;
            }
        }
        root.notificationsPrimed = true;
    }



    function shortDate(value) {
        var date = new Date(String(value) + "T12:00:00");
        return isNaN(date.getTime()) ? value : Qt.formatDate(date, "dd.MM");
    }

    function openCharts(connectionId) {
        root.chartsVisible = true;
        if (connectionId) root.chartsSelectedId = connectionId;
        root.chartsData = null;
        root.chartsError = "";
        root.loadCharts();
        if (chartsDialog.visibility === Window.Minimized) {
            chartsDialog.showNormal();
        } else if (chartsDialog.visibility === Window.Hidden) {
            chartsDialog.show();
        }
        chartsDialog.raise();
        chartsDialog.requestActivate();
    }

    function closeCharts() {
        chartsDialog.close();
        root.chartsVisible = false;
        root.chartsData = null;
        root.chartsError = "";
    }

    function setChartsDays(days) {
        if (root.chartsDays === days) return;
        root.chartsDays = days;
        root.chartsData = null;
        root.loadCharts();
    }

    function loadCharts() {
        root.chartsError = "";
        historyRunner.connectSource(
            "python3 " + shq(root.historyPath) + " --all --days=" + root.chartsDays);
    }

    function findChart(connectionId, windowKey) {
        if (!root.chartsData || !root.chartsData.charts) return null;
        var list = root.chartsData.charts;
        for (var i = 0; i < list.length; i++) {
            if (list[i].connection === connectionId && list[i].window === windowKey) {
                return list[i];
            }
        }
        return null;
    }

    readonly property var chartGroups: {
        var groups = [];
        var list = root.data && root.data.connections ? root.data.connections : [];
        var order = ["rolling", "weekly", "monthly"];
        for (var i = 0; i < list.length; i++) {
            var connection = list[i];
            if (!connection.windows) continue;
            var keys = [];
            for (var k = 0; k < order.length; k++) {
                if (connection.windows[order[k]]) keys.push(order[k]);
            }
            if (keys.length === 0) keys = Object.keys(connection.windows);
            var charts = [];
            for (var j = 0; j < keys.length; j++) {
                var key = keys[j];
                charts.push({
                    key: key,
                    title: root.windowTitle(key),
                    shortTitle: root.windowShortTitle(key),
                    left: Number(connection.windows[key].left),
                    data: root.findChart(connection.id, key)
                });
            }
            if (charts.length > 0) {
                groups.push({
                    id: connection.id,
                    provider: connection.provider,
                    label: root.connectionLabel(connection),
                    charts: charts
                });
            }
        }
        return groups;
    }

    readonly property string scriptsDir: {
        var url = String(Qt.resolvedUrl("../scripts/"));
        if (url.indexOf("file://") === 0) url = url.substring(7);
        return decodeURIComponent(url);
    }
    readonly property string scriptPath: scriptsDir + "/subscription-quota-multi"
    readonly property string statePath: scriptsDir + "/subscription-quota-state"
    readonly property string loginPath: scriptsDir + "/subscription-quota-chatgpt-login"
    readonly property string historyPath: scriptsDir + "/subscription-quota-history"

    function shq(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'";
    }

    function stateCommand(command) {
        return "python3 " + shq(statePath) + " " + command;
    }
    readonly property string uiFont: {
        var choice = Plasmoid.configuration.fontChoice;
        if (!choice || choice === "System") {
            return Kirigami.Theme.defaultFont.family;
        }
        return choice;
    }

    property var data: null
    property var panelEntries: []
    property var windowEntries: []
    property string lastError: ""
    property string lastUpdate: ""
    property double lastCheckedMs: 0
    property double nowMs: Date.now()
    property bool settingsActive: false
    property double settingsGraceUntil: 0
    property double dataRevision: 0
    property bool loginBusy: false
    property string loginError: ""
    property var notifiedKeys: ({})
    property var lastResetTimes: ({})
    property bool notificationsPrimed: false
    property bool chartsVisible: false
    property int chartsDays: 7
    property var chartsData: null
    property string chartsError: ""
    property string chartsSelectedId: ""
    readonly property string effectiveChartsSelectedId: {
        var groups = root.chartGroups;
        if (groups.length === 0) return "";
        for (var i = 0; i < groups.length; i++) {
            if (groups[i].id === root.chartsSelectedId) return groups[i].id;
        }
        return groups[0].id;
    }
    readonly property var selectedChartGroups: {
        var groups = root.chartGroups;
        var id = root.effectiveChartsSelectedId;
        for (var i = 0; i < groups.length; i++) {
            if (groups[i].id === id) return [groups[i]];
        }
        return [];
    }
    readonly property var chartsProviderModel: {
        var groups = root.chartGroups;
        var model = [];
        for (var i = 0; i < groups.length; i++) {
            model.push({
                label: root.providerName(groups[i].provider) + " · " + groups[i].label,
                value: groups[i].id
            });
        }
        return model;
    }

    readonly property var connectionLabelsMap: {
        var raw = Plasmoid.configuration.connectionLabels;
        if (!raw) return ({});
        try {
            return JSON.parse(raw) || ({});
        } catch (error) {
            return ({});
        }
    }

    function connectionLabel(connection) {
        if (!connection) return "";
        var custom = connectionLabelsMap[connection.id];
        if (custom) return String(custom);
        return connection.label || providerName(connection.provider);
    }

    readonly property var providerDisplayMap: {
        var raw = Plasmoid.configuration.providerDisplay;
        if (!raw) return ({});
        try {
            return JSON.parse(raw) || ({});
        } catch (error) {
            return ({});
        }
    }

    readonly property bool stale: {
        var list = data && data.connections ? data.connections : [];
        for (var i = 0; i < list.length; i++) {
            if (list[i].stale) return true;
        }
        return false;
    }
    readonly property bool paused: {
        var list = data && data.connections ? data.connections : [];
        for (var i = 0; i < list.length; i++) {
            if (list[i].paused) return true;
        }
        return false;
    }
    readonly property var pausedConnections: {
        var list = data && data.connections ? data.connections : [];
        var result = [];
        for (var i = 0; i < list.length; i++) {
            if (list[i].paused) result.push(list[i]);
        }
        return result;
    }

    readonly property string updatedMode: Plasmoid.configuration.updatedMode || "time"
    readonly property string resetFormat: Plasmoid.configuration.resetFormat || "short"
    readonly property string updatedFormat: Plasmoid.configuration.updatedFormat || "short"
    readonly property string percentMode: Plasmoid.configuration.percentMode || "left"

    readonly property bool monochrome: Plasmoid.configuration.monochrome === true
    readonly property bool showResetDate: Plasmoid.configuration.showResetDate !== false
    readonly property bool showResetCountdown: Plasmoid.configuration.showResetCountdown === true

    readonly property string panelFilter: Plasmoid.configuration.panelFilter || "all"
    readonly property string windowFilter: Plasmoid.configuration.windowFilter || "all"
    readonly property string panelMode: Plasmoid.configuration.panelMode || "all"
    readonly property string panelIds: Plasmoid.configuration.panelIds || ""
    readonly property string windowMode: Plasmoid.configuration.windowMode || "all"
    readonly property string windowIds: Plasmoid.configuration.windowIds || ""
    readonly property bool refreshHidden: Plasmoid.configuration.refreshHidden !== false
    readonly property bool autoRefresh: Plasmoid.configuration.autoRefresh !== false
    readonly property bool providerRefresh: Plasmoid.configuration.providerRefresh === true
    readonly property bool showPanel: Plasmoid.configuration.showPanel !== false

    readonly property real panelScale: {
        var scale = Number(Plasmoid.configuration.panelScale);
        if (isNaN(scale) || scale < 50 || scale > 200) {
            scale = 100;
        }
        return scale / 100;
    }
    readonly property real popupScale: {
        var scale = Number(Plasmoid.configuration.popupScale);
        if (isNaN(scale) || scale < 50 || scale > 200) {
            scale = 100;
        }
        return scale / 100;
    }
    readonly property real panelIconScale: {
        var scale = Number(Plasmoid.configuration.panelIconScale);
        if (isNaN(scale) || scale < 50 || scale > 200) {
            scale = 100;
        }
        return scale / 100;
    }
    readonly property real popupIconScale: {
        var scale = Number(Plasmoid.configuration.popupIconScale);
        if (isNaN(scale) || scale < 50 || scale > 200) {
            scale = 100;
        }
        return scale / 100;
    }
    readonly property string panelIconPosition: Plasmoid.configuration.panelIconPosition || "left"
    readonly property int panelIconPadding: {
        var value = Number(Plasmoid.configuration.panelIconPadding);
        return isNaN(value) ? 4 : Math.max(0, Math.min(20, value));
    }
    readonly property int panelProviderSpacing: {
        var value = Number(Plasmoid.configuration.panelProviderSpacing);
        return isNaN(value) ? 10 : Math.max(0, Math.min(40, value));
    }
    readonly property bool panelProviderSeparator: Plasmoid.configuration.panelProviderSeparator !== false
    readonly property int panelSeparatorWidth: {
        var value = Number(Plasmoid.configuration.panelSeparatorWidth);
        return isNaN(value) ? 1 : Math.max(1, Math.min(40, value));
    }
    readonly property int panelSeparatorHeight: {
        var value = Number(Plasmoid.configuration.panelSeparatorHeight);
        return isNaN(value) ? 60 : Math.max(10, Math.min(100, value));
    }
    readonly property int popupIconPadding: {
        var value = Number(Plasmoid.configuration.popupIconPadding);
        return isNaN(value) ? 6 : Math.max(0, Math.min(20, value));
    }
    readonly property string panelLayout: Plasmoid.configuration.panelLayout || "inline"
    readonly property string panelMetricLayout: Plasmoid.configuration.panelMetricLayout || "inline"
    readonly property string panelBarScope: Plasmoid.configuration.panelBarScope || "value"
    readonly property string panelLabelPosition: Plasmoid.configuration.panelLabelPosition || "left"
    readonly property string panelLabelAlign: Plasmoid.configuration.panelLabelAlign || "center"
    readonly property string panelWindowLabelPosition: Plasmoid.configuration.panelWindowLabelPosition || "left"
    readonly property string panelWindowLabelAlign: Plasmoid.configuration.panelWindowLabelAlign || "center"
    readonly property real panelCaptionScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.panelCaptionScale) || 100)) / 100
    readonly property real panelWindowScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.panelWindowScale) || 100)) / 100
    readonly property real panelValueScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.panelValueScale) || 100)) / 100
    readonly property real panelResetScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.panelResetScale) || 100)) / 100
    readonly property real popupTitleScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupTitleScale) || 100)) / 100
    readonly property real popupProviderScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupProviderScale) || 100)) / 100
    readonly property real popupWindowScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupWindowScale) || 100)) / 100
    readonly property real popupValueScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupValueScale) || 100)) / 100
    readonly property real popupResetScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupResetScale) || 100)) / 100
    readonly property real popupUpdatedScale: Math.max(50, Math.min(200, Number(Plasmoid.configuration.popupUpdatedScale) || 100)) / 100
    readonly property int panelPadding: {
        var value = Number(Plasmoid.configuration.panelPadding);
        return isNaN(value) ? 4 : Math.max(0, Math.min(20, value));
    }
    readonly property int panelBarHeight: {
        var value = Number(Plasmoid.configuration.panelBarHeight);
        return isNaN(value) ? 3 : Math.max(1, Math.min(8, value));
    }
    readonly property int windowPadding: {
        var value = Number(Plasmoid.configuration.windowPadding);
        return isNaN(value) ? 10 : Math.max(0, Math.min(30, value));
    }
    readonly property int windowSpacing: {
        var value = Number(Plasmoid.configuration.windowSpacing);
        return isNaN(value) ? 6 : Math.max(0, Math.min(20, value));
    }
    readonly property int windowSectionSpacing: {
        var value = Number(Plasmoid.configuration.windowSectionSpacing);
        return isNaN(value) ? 10 : Math.max(0, Math.min(30, value));
    }
    readonly property bool windowSeparator: Plasmoid.configuration.windowSeparator !== false
    readonly property int windowBarHeight: {
        var value = Number(Plasmoid.configuration.windowBarHeight);
        return isNaN(value) ? 5 : Math.max(1, Math.min(10, value));
    }
    readonly property int windowCardHeight: {
        var value = Number(Plasmoid.configuration.windowCardHeight);
        return isNaN(value) ? 60 : Math.max(40, Math.min(120, value));
    }
    readonly property int windowCardRadius: {
        var value = Number(Plasmoid.configuration.windowCardRadius);
        return isNaN(value) ? 12 : Math.max(0, Math.min(24, value));
    }
    readonly property real backgroundOpacity: {
        var value = Number(Plasmoid.configuration.backgroundOpacity);
        return isNaN(value) ? 0.06 : Math.max(0, Math.min(30, value)) / 100;
    }
    readonly property int warnBelow: {
        var value = Number(Plasmoid.configuration.warnBelow);
        return isNaN(value) ? 50 : Math.max(0, Math.min(100, value));
    }
    readonly property int lowBelow: {
        var value = Number(Plasmoid.configuration.lowBelow);
        return isNaN(value) ? 20 : Math.max(0, Math.min(100, value));
    }
    readonly property color goodColor: "#3ddc84"
    readonly property color warnColor: "#ffb648"
    readonly property color lowColor: "#ff5f5f"

    readonly property real colorBrightness: {
        var value = Number(Plasmoid.configuration.colorBrightness);
        return isNaN(value) ? 1 : Math.max(50, Math.min(150, value)) / 100;
    }

    readonly property string providerTitle: root.tr("Subscription limits")

    readonly property var providerOrderList: {
        var raw = String(Plasmoid.configuration.providerOrder || "opencode-go,openai");
        var parts = raw.split(",");
        var result = [];
        for (var i = 0; i < parts.length; i++) {
            var value = parts[i].trim();
            if (value !== "") result.push(value);
        }
        return result;
    }

    function providerRank(provider) {
        var index = providerOrderList.indexOf(provider);
        return index < 0 ? 99 : index;
    }

    function sortByProvider(entries) {
        for (var i = 0; i < entries.length; i++) entries[i].sortIndex = i;
        entries.sort(function (a, b) {
            var diff = providerRank(a.provider) - providerRank(b.provider);
            if (diff !== 0) return diff;
            return a.sortIndex - b.sortIndex;
        });
        return entries;
    }

    function providerName(provider) {
        if (provider === "opencode-go") return "OpenCode";
        if (provider === "openai") return "ChatGPT";
        return provider || root.tr("Subscriptions");
    }

    function providerIcon(provider) {
        if (provider === "openai") return "ProviderIcon-codex.svg";
        if (provider === "opencode-go") return "ProviderIcon-opencode.svg";
        return "";
    }

    function actualWindow(connection, key) {
        if (!connection || !connection.windows) return null;
        return connection.windows[key] || null;
    }

    function leftFor(connection, key) {
        var window = actualWindow(connection, key);
        return window ? window.left : -1;
    }

    function shownValue(left) {
        if (left < 0) return -1;
        return root.percentMode === "used" ? 100 - left : left;
    }

    function providerDefaults(provider) {
        if (provider === "openai") {
            return {
                panelWindow: "weekly",
                panelWindows: ["weekly"],
                windowWindows: ["rolling", "weekly"],
                panelWindowLabels: true,
                windowLabels: {},
                panelCaption: true,
                panelBar: true,
                panelReset: false,
                panelIcon: true,
                notifyLow: false,
                notifyLowPercent: 20,
                notifyReset: false
            };
        }
        return {
            panelWindow: "monthly",
            panelWindows: ["monthly"],
            windowWindows: ["rolling", "weekly", "monthly"],
            panelWindowLabels: true,
            windowLabels: {},
            panelCaption: true,
            panelBar: true,
            panelReset: false,
            panelIcon: true,
            notifyLow: false,
            notifyLowPercent: 20,
            notifyReset: false
        };
    }

    function providerConfig(provider) {
        var defaults = providerDefaults(provider);
        var configured = providerDisplayMap[provider] || ({});
        var result = {
            panelWindow: configured.panelWindow || defaults.panelWindow,
            panelWindows: Array.isArray(configured.panelWindows) && configured.panelWindows.length > 0
                ? configured.panelWindows
                : (configured.panelWindow ? [configured.panelWindow] : defaults.panelWindows),
            panelWindowLabels: configured.panelWindowLabels !== undefined
                ? configured.panelWindowLabels === true : defaults.panelWindowLabels,
            windowLabels: configured.windowLabels && typeof configured.windowLabels === "object"
                ? configured.windowLabels : ({}),
            windowWindows: Array.isArray(configured.windowWindows)
                ? configured.windowWindows : defaults.windowWindows,
            panelCaption: configured.panelCaption !== undefined
                ? configured.panelCaption === true : defaults.panelCaption,
            panelBar: configured.panelBar !== undefined
                ? configured.panelBar === true : defaults.panelBar,
            panelReset: configured.panelReset !== undefined
                ? configured.panelReset === true : defaults.panelReset,
            panelIcon: configured.panelIcon !== undefined
                ? configured.panelIcon === true : defaults.panelIcon,
            panelLabel: configured.panelLabel || "",
            notifyLow: configured.notifyLow !== undefined
                ? configured.notifyLow === true : defaults.notifyLow,
            notifyLowPercent: isNaN(Number(configured.notifyLowPercent))
                ? defaults.notifyLowPercent
                : Math.max(1, Math.min(100, Number(configured.notifyLowPercent))),
            notifyReset: configured.notifyReset !== undefined
                ? configured.notifyReset === true : defaults.notifyReset
        };
        return result;
    }

    function selectedWindowKeys(connection) {
        if (!connection || !connection.windows) return [];
        var available = Object.keys(connection.windows);
        var config = providerConfig(connection.provider);
        var configured = [];
        for (var c = 0; c < config.windowWindows.length; c++) {
            if (available.indexOf(config.windowWindows[c]) !== -1) {
                configured.push(config.windowWindows[c]);
            }
        }
        if (configured.length > 0) return configured;
        return available;
    }

    function primaryKey(connection) {
        if (!connection || !connection.windows) return "";
        var config = providerConfig(connection.provider);
        if (connection.windows[config.panelWindow]) {
            return config.panelWindow;
        }
        var keys = selectedWindowKeys(connection);
        return keys.length > 0 ? keys[0] : "";
    }

    function windowTitle(key) {
        if (key === "rolling") return root.tr("5 hours");
        if (key === "weekly") return root.tr("Week");
        if (key === "monthly") return root.tr("Month");
        return key;
    }

    function windowShortTitle(key) {
        if (key === "rolling") return root.tr("5h");
        if (key === "weekly") return root.tr("Week", "short");
        if (key === "monthly") return root.tr("Month", "short");
        return key;
    }

    function panelWindowTitle(provider, key) {
        var labels = providerConfig(provider).windowLabels || ({});
        if (labels[key]) return String(labels[key]);
        return windowShortTitle(key);
    }

    function windowTitleFor(provider, key, shortForm) {
        return shortForm ? windowShortTitle(key) : windowTitle(key);
    }

    function panelWindowKeys(connection) {
        if (!connection || !connection.windows) return [];
        var config = providerConfig(connection.provider);
        var available = Object.keys(connection.windows);
        var result = [];
        for (var i = 0; i < config.panelWindows.length; i++) {
            var key = config.panelWindows[i];
            if (available.indexOf(key) !== -1) result.push(key);
        }
        if (result.length > 0) return result;
        var legacy = config.panelWindow;
        if (legacy && available.indexOf(legacy) !== -1) return [legacy];
        return available.slice(0, 1);
    }

    function connectionById(connectionId) {
        if (!data || !data.connections) return null;
        for (var i = 0; i < data.connections.length; i++) {
            if (data.connections[i].id === connectionId) return data.connections[i];
        }
        return null;
    }

    function buildPanelEntries() {
        if (!data || !data.connections) return [];
        var ids = data.panel || [];
        var result = [];
        for (var i = 0; i < ids.length; i++) {
            var connection = connectionById(ids[i]);
            if (!connection) continue;
            var config = providerConfig(connection.provider);
            var keys = panelWindowKeys(connection);
            var metrics = [];
            for (var j = 0; j < keys.length; j++) {
                var key = keys[j];
                var window = actualWindow(connection, key);
                if (!window) continue;
                metrics.push({
                    key: key,
                    label: panelWindowTitle(connection.provider, key),
                    left: window.left,
                    resets_at: window.resets_at || "",
                    valueText: root.shownValue(window.left) < 0 ? "?" : root.shownValue(window.left) + "%",
                    resetText: root.resetText(window, true),
                    color: root.colorFor(window.left)
                });
            }
            if (metrics.length === 0) continue;
            var label = config.panelLabel || providerName(connection.provider);
            var caption = label;
            result.push({
                id: connection.id,
                provider: connection.provider,
                label: label,
                caption: caption,
                metrics: metrics,
                showCaption: config.panelCaption,
                showIcon: config.panelIcon,
                showBar: config.panelBar,
                showReset: config.panelReset,
                showWindowLabels: config.panelWindowLabels,
                stale: !!connection.stale,
                paused: !!connection.paused
            });
        }
        return sortByProvider(result);
    }

    function buildWindowEntries() {
        if (!data || !data.connections) return [];
        var ids = data.window || [];
        var order = ["rolling", "weekly", "monthly"];
        var result = [];
        for (var i = 0; i < ids.length; i++) {
            var connection = connectionById(ids[i]);
            if (!connection) continue;
            var windows = [];
            var selected = selectedWindowKeys(connection);
            for (var j = 0; j < selected.length; j++) {
                var key = selected[j];
                var window = actualWindow(connection, key);
                if (!window) continue;
                windows.push({
                    key: key,
                    left: window.left,
                    resets_at: window.resets_at
                });
            }
            result.push({
                id: connection.id,
                provider: connection.provider,
                label: connectionLabel(connection),
                checkedAt: connection.checked_at || "",
                windows: windows,
                stale: !!connection.stale,
                paused: !!connection.paused
            });
        }
        return sortByProvider(result);
    }

    function colorFor(value) {
        if (value < 0) return adjustColor(Kirigami.Theme.disabledTextColor);
        var base;
        if (monochrome) {
            base = Kirigami.Theme.textColor;
        } else if (value <= lowBelow) {
            base = root.lowColor;
        } else if (value <= warnBelow) {
            base = root.warnColor;
        } else {
            base = root.goodColor;
        }
        return adjustColor(base);
    }

    function adjustColor(sourceColor) {
        var factor = root.colorBrightness;
        if (factor >= 1) {
            var lighten = factor - 1;
            return Qt.rgba(
                sourceColor.r + (1 - sourceColor.r) * lighten,
                sourceColor.g + (1 - sourceColor.g) * lighten,
                sourceColor.b + (1 - sourceColor.b) * lighten,
                sourceColor.a);
        }
        return Qt.rgba(sourceColor.r * factor, sourceColor.g * factor, sourceColor.b * factor, sourceColor.a);
    }

    function captionFontPx() {
        return Math.max(6, Math.round(9.5 * root.panelScale * root.panelCaptionScale));
    }

    function windowFontPx() {
        return Math.max(6, Math.round(8 * root.panelScale * root.panelWindowScale));
    }

    function valueFontPx() {
        return Math.max(8, Math.round((root.panelEntries.length > 1 ? 17 : 21) * root.panelScale * root.panelValueScale));
    }

    function resetFontPx() {
        return Math.max(6, Math.round(8 * root.panelScale * root.panelResetScale));
    }

    function popupTitlePx() {
        return Math.round(18 * root.popupScale * root.popupTitleScale);
    }

    function popupProviderPx() {
        return Math.round(13 * root.popupScale * root.popupProviderScale);
    }

    function popupWindowPx() {
        return Math.round(15 * root.popupScale * root.popupWindowScale);
    }

    function popupValuePx() {
        return Math.round(26 * root.popupScale * root.popupValueScale);
    }

    function popupResetPx() {
        return Math.round(12 * root.popupScale * root.popupResetScale);
    }

    function popupUpdatedPx() {
        return Math.round(10 * root.popupScale * root.popupUpdatedScale);
    }

    function weightFor(name) {
        if (name === "Normal") return Font.Normal;
        if (name === "Medium") return Font.Medium;
        if (name === "DemiBold") return Font.DemiBold;
        if (name === "Black") return Font.Black;
        return Font.Bold;
    }

    function unitLetter(unit) {
        if (unit === "d") return root.tr("d");
        if (unit === "h") return root.tr("h");
        if (unit === "m") return root.tr("m");
        return root.tr("s");
    }

    function formatDuration(ms, format) {
        var total = Math.max(0, Math.floor(ms / 1000));
        var days = Math.floor(total / 86400);
        var hours = Math.floor((total % 86400) / 3600);
        var minutes = Math.floor((total % 3600) / 60);
        var seconds = total % 60;
        var totalHours = days * 24 + hours;
        var dayLetter = root.unitLetter("d");
        var hourLetter = root.unitLetter("h");
        var minuteLetter = root.unitLetter("m");
        var secondLetter = root.unitLetter("s");
        var pad = function (value) { return (value < 10 ? "0" : "") + value; };

        if (format === "decimal") {
            if (days > 0) return (days + hours / 24).toFixed(1) + dayLetter;
            if (hours > 0) return (hours + minutes / 60).toFixed(1) + hourLetter;
            if (minutes > 0) return (minutes + seconds / 60).toFixed(1) + minuteLetter;
            return seconds + secondLetter;
        }
        if (format === "clock") {
            return pad(totalHours) + ":" + pad(minutes) + ":" + pad(seconds);
        }
        if (format === "clockHM") {
            return pad(totalHours) + ":" + pad(minutes);
        }
        if (format === "minutes") {
            var allMinutes = Math.floor(total / 60);
            return (allMinutes > 0 ? allMinutes + minuteLetter : seconds + secondLetter);
        }
        if (format === "hours") {
            return (total / 3600).toFixed(1) + hourLetter;
        }
        if (format === "dh") {
            if (days > 0) return days + dayLetter + (hours > 0 ? " " + hours + hourLetter : "");
            if (hours > 0) return hours + hourLetter;
            if (minutes > 0) return minutes + minuteLetter;
            return seconds + secondLetter;
        }
        if (format === "hm") {
            if (totalHours > 0) return totalHours + hourLetter + (minutes > 0 ? " " + minutes + minuteLetter : "");
            if (minutes > 0) return minutes + minuteLetter;
            return seconds + secondLetter;
        }
        if (format === "compact") {
            if (days > 0) return days + dayLetter + (hours > 0 ? " " + hours + hourLetter : "");
            if (hours > 0) return hours + hourLetter + (minutes > 0 ? " " + minutes + minuteLetter : "");
            if (minutes > 0) return minutes + minuteLetter + (seconds > 0 ? " " + seconds + secondLetter : "");
            return seconds + secondLetter;
        }
        if (format === "largest") {
            if (days > 0) return days + dayLetter;
            if (hours > 0) return hours + hourLetter;
            if (minutes > 0) return minutes + minuteLetter;
            return seconds + secondLetter;
        }

        var parts = [];
        if (days > 0) parts.push(days + dayLetter);
        if (hours > 0) parts.push(hours + hourLetter);
        if (minutes > 0) parts.push(minutes + minuteLetter);
        if (format === "full" && seconds > 0) parts.push(seconds + secondLetter);
        if (parts.length === 0) parts.push(seconds + secondLetter);
        return parts.join(" ");
    }

    function resetDate(window) {
        if (!window || !window.resets_at) return "-";
        var date = new Date(window.resets_at);
        return isNaN(date.getTime()) ? window.resets_at : Qt.formatDateTime(date, "dd.MM HH:mm");
    }

    function countdown(window) {
        if (!window || !window.resets_at) return "-";
        var ms = new Date(window.resets_at).getTime() - root.nowMs;
        return isNaN(ms) ? "?" : root.formatDuration(Math.max(0, ms), root.resetFormat);
    }

    function resetText(window, forPanel) {
        var parts = [];
        if (root.showResetDate) parts.push(root.resetDate(window));
        if (root.showResetCountdown) {
            var countdown = root.countdown(window);
            parts.push(forPanel ? countdown : root.trf("in %1", countdown));
        }
        if (parts.length === 0) return "";
        return forPanel ? parts.join(" · ") : root.trf("Reset %1", parts.join(" · "));
    }

    function updatedRelative() {
        if (!root.lastCheckedMs) return "";
        var diff = Math.max(0, root.nowMs - root.lastCheckedMs);
        return root.trf("%1 ago", root.formatDuration(diff, root.updatedFormat));
    }

    function updatedText() {
        var absolute = root.lastUpdate;
        var relative = root.updatedRelative();
        if (root.updatedMode === "relative") return relative;
        if (root.updatedMode === "both") {
            return absolute && relative ? absolute + " · " + relative : (absolute || relative);
        }
        return absolute;
    }

    function connectionUpdatedText(value) {
        if (!value) return "";
        var date = new Date(value);
        if (isNaN(date.getTime())) return "";
        var relative = root.trf("%1 ago",
            root.formatDuration(Math.max(0, root.nowMs - date.getTime())));
        if (root.updatedMode === "relative") return relative;
        var absolute = Qt.formatDateTime(date, "HH:mm");
        if (root.updatedMode === "both") return absolute + " · " + relative;
        return absolute;
    }

    function nextTryText() {
        if (!root.autoRefresh || root.paused || !data || !data.connections) return "";
        var next = 0;
        for (var i = 0; i < data.connections.length; i++) {
            next = Math.max(next, Number(data.connections[i].next_try_at) || 0);
        }
        if (next <= 0) return "";
        var seconds = next - Math.floor(root.nowMs / 1000);
        if (seconds <= 0) return "";
        return root.trf("Retry in %1 min", Math.ceil(seconds / 60));
    }

    function rebuildEntries() {
        root.panelEntries = root.buildPanelEntries();
        root.windowEntries = root.buildWindowEntries();
    }

    function applyMarkerText(text) {
        if (Date.now() < root.settingsGraceUntil) return;
        var open = false;
        try {
            var state = JSON.parse(String(text).trim() || "{}");
            open = state.open === true && (Date.now() - Number(state.ts || 0)) < 7000;
        } catch (error) {
            open = false;
        }
        if (root.settingsActive !== open) {
            root.settingsActive = open;
            if (!open && root.expanded) {
                root.expanded = false;
            }
        }
    }

    function applyRevisionText(text) {
        var revision = Number(String(text).trim()) || 0;
        if (revision > root.dataRevision) {
            root.dataRevision = revision;
            root.reloadData();
        }
    }

    function openSettings() {
        root.settingsActive = true;
        root.settingsGraceUntil = Date.now() + 8000;
        Plasmoid.internalAction("configure").trigger();
    }

    function parse(text) {
        try {
            var parsed = JSON.parse(text.trim());
            if (!parsed.ok) {
                root.lastError = root.scriptErrorText(parsed);
                return;
            }
            root.data = parsed;
            root.panelEntries = root.buildPanelEntries();
            root.windowEntries = root.buildWindowEntries();
            root.lastError = "";
            if (root.chartsVisible) root.loadCharts();
            if (parsed.generated_at) {
                var checked = new Date(parsed.generated_at);
                if (!isNaN(checked.getTime())) {
                    root.lastUpdate = Qt.formatDateTime(checked, "HH:mm");
                    root.lastCheckedMs = checked.getTime();
                }
                root.checkNotifications();
            }
            if (parsed.errors && parsed.errors.length > 0) {
                root.lastError = root.scriptErrorText(parsed.errors[0]);
            }
            for (var i = 0; i < (parsed.connections || []).length; i++) {
                if (parsed.connections[i].error) {
                    root.lastError = root.scriptErrorText(parsed.connections[i]);
                    break;
                }
            }
        } catch (error) {
            root.lastError = root.tr("could not read response");
        }
    }

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []

        onNewData: function (source, data) {
            var out = data["stdout"] || "";
            disconnectSource(source);
            root.parse(out);
        }

        function refresh(force, cached, provider) {
            var command = "python3 " + shq(root.scriptPath)
                + " --panel-filter=" + root.panelFilter
                + " --panel-mode=" + root.panelMode
                + " --panel-ids=" + root.panelIds
                + " --window-filter=" + root.windowFilter
                + " --window-mode=" + root.windowMode
                + " --window-ids=" + root.windowIds
                + " --refresh-hidden=" + (root.refreshHidden ? "1" : "0");
            if (force) command += " --force=1";
            if (cached) command += " --cached-only=1";
            if (provider) command += " --force-provider=" + shq(provider);
            connectSource(command);
        }

        function refreshCached() {
            refresh(false, true);
        }

        function refreshProvider(provider) {
            refresh(false, false, provider);
        }
    }

    P5Support.DataSource {
        id: loginRunner
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            root.loginBusy = false;
            var out = data["stdout"] || "";
            var err = data["stderr"] || "";
            var connected = false;
            try {
                var parsed = JSON.parse(out.trim());
                connected = !!parsed && parsed.connected === true;
            } catch (error) {
                connected = false;
            }
            if (connected) {
                root.loginError = "";
                runner.refresh(true);
            } else {
                root.loginError = root.signInErrorText(err || out);
            }
        }
    }

    P5Support.DataSource {
        id: notifyRunner
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
        }
    }

    P5Support.DataSource {
        id: historyRunner
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            var out = data["stdout"] || "";
            try {
                var parsed = JSON.parse(out.trim());
                if (!parsed.ok) {
                    root.chartsData = null;
                    root.chartsError = root.tr("Could not load history");
                    return;
                }
                root.chartsData = parsed;
                root.chartsError = "";
            } catch (error) {
                root.chartsData = null;
                root.chartsError = root.tr("Could not load history");
            }
        }
    }

    function reloadData() {
        if (root.autoRefresh) {
            runner.refresh(false);
        } else {
            runner.refreshCached();
        }
    }

    Component.onCompleted: {
        if (!root.autoRefresh) root.reloadData();
    }

    Timer {
        interval: 60000
        running: root.autoRefresh
        repeat: true
        triggeredOnStart: true
        onTriggered: runner.refresh(false)
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (revisionProbe.connectedSources.length > 0) return;
            revisionProbe.connectSource(root.stateCommand("revision"));
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.nowMs = Date.now()
    }

    Timer {
        interval: 1000
        running: root.expanded || root.settingsActive
        repeat: true
        onTriggered: {
            if (Date.now() < root.settingsGraceUntil) return;
            if (markerProbe.connectedSources.length > 0) return;
            markerProbe.connectSource(root.stateCommand("marker"));
        }
    }

    P5Support.DataSource {
        id: revisionProbe
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            root.applyRevisionText(data["stdout"] || "");
        }
    }

    P5Support.DataSource {
        id: markerProbe
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            disconnectSource(source);
            root.applyMarkerText(data["stdout"] || "");
        }
    }

    Connections {
        target: Plasmoid.configuration
        function onValueChanged(key, value) {
            if (key === "connectionLabels" || key === "providerDisplay" || key === "providerOrder") {
                root.rebuildEntries();
            }
            if (key === "panelMode" || key === "panelIds" || key === "windowMode"
                    || key === "windowIds" || key === "refreshHidden"
                    || key === "panelFilter" || key === "windowFilter") {
                root.reloadData();
            }
        }
    }

    hideOnWindowDeactivate: !root.settingsActive

    toolTipMainText: root.providerTitle
    toolTipSubText: {
        if (!root.data) return root.lastError || root.tr("no data");
        var lines = [];
        for (var i = 0; i < root.windowEntries.length; i++) {
            var entry = root.windowEntries[i];
            lines.push(root.providerName(entry.provider) + " · " + entry.label);
            for (var j = 0; j < entry.windows.length; j++) {
                var window = entry.windows[j];
                lines.push("  " + root.windowTitle(window.key) + ": "
                    + root.shownValue(window.left) + "%"
                    + (root.resetText(window, true)
                        ? root.trf(", reset %1", root.resetText(window, true)) : ""));
            }
        }
        if (root.autoRefresh && root.paused) lines.push(root.tr("Auto-check stopped: the provider rejected the key or session."));
        if (!root.autoRefresh) lines.push(root.tr("Automatic tracking is off."));
        if (root.lastUpdate) lines.push(root.trf("Updated: %1", root.updatedText()));
        var retry = root.nextTryText();
        if (retry) lines.push(retry);
        return lines.join("\n") || root.tr("no data");
    }

    compactRepresentation: Rectangle {
        id: compact

        readonly property real panelThickness: {
            if (Plasmoid.formFactor === PlasmaCore.Types.Vertical) {
                return compact.width > 0 ? compact.width : compact.height;
            }
            return compact.height > 0 ? compact.height : compact.width;
        }
        readonly property real iconSide: {
            var tick = root.nowMs;
            var available = compact.panelThickness - root.panelPadding * 2;
            var preferred = Math.round(24 * root.panelScale);
            var side = Math.min(available, preferred);
            if (!isFinite(side) || side <= 0) side = preferred;
            return Math.max(14, Math.round(side));
        }

        readonly property real fitScale: {
            var available = compact.height - root.panelPadding * 2;
            var needed = compactContent.implicitHeight;
            if (compact.height <= 0 || needed <= 0 || needed <= available) return 1;
            return Math.max(0.4, available / needed);
        }

        implicitWidth: {
            if (!root.showPanel) return compact.iconSide + root.panelPadding * 2;
            var tick = root.nowMs;
            var content = compactContent.implicitWidth * compact.fitScale;
            if (!isFinite(content) || content <= 0) content = 28;
            return Math.max(28, content + root.panelPadding * 2);
        }
        implicitHeight: {
            if (!root.showPanel) return compact.iconSide + root.panelPadding * 2;
            var content = compactContent.implicitHeight;
            if (!isFinite(content) || content <= 0) content = 24;
            return Math.max(24, content + root.panelPadding * 2);
        }
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.minimumHeight: 0
        Layout.preferredHeight: implicitHeight
        radius: 12
        clip: true
        color: Qt.rgba(1, 1, 1, Math.min(0.30, root.backgroundOpacity + (compactMouse.containsMouse ? 0.04 : 0)))
        opacity: root.stale ? 0.65 : 1

        RowLayout {
            id: compactContent
            anchors.centerIn: parent
            spacing: 0
            visible: root.showPanel
            transform: Scale {
                origin.x: compactContent.width / 2
                origin.y: compactContent.height / 2
                xScale: compact.fitScale
                yScale: compact.fitScale
            }

            Text {
                visible: root.panelEntries.length === 0
                text: "?"
                font.family: root.uiFont
                font.pixelSize: root.valueFontPx()
                color: Kirigami.Theme.disabledTextColor
            }

            Repeater {
                model: root.panelEntries

                delegate: RowLayout {
                    required property var modelData
                    required property int index
                    spacing: 0

                    readonly property real previousTrailingPad: {
                        if (root.panelIconPosition !== "right" || index <= 0) return 0;
                        var previous = root.panelEntries[index - 1];
                        if (!previous || previous.showIcon !== true) return 0;
                        return root.panelIconPadding;
                    }
                    readonly property real nextLeadingPad: {
                        if (root.panelIconPosition !== "left") return 0;
                        if (!modelData || modelData.showIcon !== true) return 0;
                        return root.panelIconPadding;
                    }
                    readonly property real separatorGap: Math.max(root.panelProviderSpacing,
                        previousTrailingPad, nextLeadingPad)

                    Item {
                        id: separatorSlot
                        visible: index > 0 && root.panelProviderSeparator
                        readonly property real contentScale: Math.max(0.01, compact.fitScale)
                        readonly property int lineWidth: Math.max(1,
                            Math.round(root.panelSeparatorWidth / contentScale))
                        Layout.preferredWidth: lineWidth
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: separatorGap - previousTrailingPad
                        Layout.rightMargin: separatorGap - nextLeadingPad

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            width: separatorSlot.lineWidth
                            height: Math.max(2, Math.round(Math.min(
                                compact.height * root.panelSeparatorHeight / 100,
                                compact.height) / separatorSlot.contentScale))
                            color: Qt.rgba(1, 1, 1, 0.10)
                        }
                    }

                    PanelEntry {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: index > 0 && !root.panelProviderSeparator
                            ? Math.max(0, root.panelProviderSpacing
                                - previousTrailingPad - nextLeadingPad) : 0
                        entry: modelData
                        iconFile: root.providerIcon(modelData.provider)
                        iconPx: Math.max(8, Math.round(12 * root.panelScale * root.panelIconScale))
                        iconPosition: root.panelIconPosition
                        iconPadding: root.panelIconPadding
                        fontFamily: root.uiFont
                        labelPosition: root.panelLabelPosition
                        labelAlign: root.panelLabelAlign
                        windowLabelPosition: root.panelWindowLabelPosition
                        windowLabelAlign: root.panelWindowLabelAlign
                        metricLayout: root.panelMetricLayout
                        barScope: root.panelBarScope
                        captionPx: root.captionFontPx()
                        windowPx: root.windowFontPx()
                        valuePx: root.valueFontPx()
                        resetPx: root.resetFontPx()
                        barHeight: root.panelBarHeight
                        captionWeight: root.weightFor(Plasmoid.configuration.panelCaptionWeight)
                        valueWeight: root.weightFor(Plasmoid.configuration.panelValueWeight)
                        windowWeight: root.weightFor(Plasmoid.configuration.panelCaptionWeight)
                        resetWeight: Font.Normal
                        metricSpacing: Math.max(4, Math.round(6 * root.panelScale))
                    }
                }
            }
        }

        Kirigami.Icon {
            id: compactIcon
            anchors.centerIn: parent
            visible: !root.showPanel
            source: "speedometer-symbolic"
            color: root.colorFor(root.panelEntries.length > 0 ? root.panelEntries[0].left : -1)
            implicitWidth: compact.iconSide
            implicitHeight: compact.iconSide
        }

        MouseArea {
            id: compactMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.expanded = !root.expanded
        }
    }

    Window {
        id: chartsDialog
        width: Math.round(1000 * root.popupScale)
        height: Math.round(760 * root.popupScale)
        minimumWidth: Math.round(760 * root.popupScale)
        minimumHeight: Math.round(480 * root.popupScale)
        title: root.tr("Activity")
        color: Kirigami.Theme.backgroundColor
        flags: Qt.Window | Qt.WindowTitleHint | Qt.WindowSystemMenuHint
            | Qt.WindowMinimizeButtonHint | Qt.WindowMaximizeButtonHint
            | Qt.WindowCloseButtonHint
        onVisibleChanged: root.chartsVisible = visible

        Item {
            width: chartsDialog.width
            height: chartsDialog.height

            Shortcut {
                sequence: "Escape"
                onActivated: root.closeCharts()
            }

            ColumnLayout {
                id: chartsRoot
                anchors.fill: parent
                anchors.margins: Math.max(10, Math.round(14 * root.popupScale))
                spacing: root.windowSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: root.tr("Activity")
                        font.family: root.uiFont
                        font.pixelSize: root.popupTitlePx()
                        font.weight: Font.Bold
                    }

                    NoWheelComboBox {
                        Layout.preferredWidth: Math.round(260 * root.popupScale)
                        textRole: "label"
                        valueRole: "value"
                        model: root.chartsProviderModel
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        currentIndex: {
                            var model = root.chartsProviderModel;
                            for (var i = 0; i < model.length; i++) {
                                if (model[i].value === root.effectiveChartsSelectedId) return i;
                            }
                            return 0;
                        }
                        onActivated: root.chartsSelectedId = currentValue
                    }

                    PlasmaComponents3.Button {
                        text: root.tr("7 days")
                        checkable: true
                        checked: root.chartsDays === 7
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        onClicked: root.setChartsDays(7)
                    }
                    PlasmaComponents3.Button {
                        text: root.tr("30 days")
                        checkable: true
                        checked: root.chartsDays === 30
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        onClicked: root.setChartsDays(30)
                    }
                    PlasmaComponents3.ToolButton {
                        icon.name: "dialog-close"
                        implicitWidth: Math.round(28 * root.popupScale)
                        implicitHeight: Math.round(28 * root.popupScale)
                        onClicked: root.closeCharts()
                        PlasmaComponents3.ToolTip.text: root.tr("Close")
                        PlasmaComponents3.ToolTip.visible: hovered
                    }
                }



                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        width: 18
                        height: 8
                        radius: 2
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: root.colorFor(100) }
                            GradientStop { position: 0.5; color: root.colorFor(root.warnBelow) }
                            GradientStop { position: 1.0; color: root.colorFor(root.lowBelow) }
                        }
                    }
                    PlasmaComponents3.Label {
                        text: root.tr("burned")
                        font.family: root.uiFont
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        color: Kirigami.Theme.disabledTextColor
                    }
                    Rectangle {
                        width: 3
                        height: 3
                        radius: 1.5
                        color: Kirigami.Theme.neutralTextColor
                    }
                    PlasmaComponents3.Label {
                        text: root.tr("reset")
                        font.family: root.uiFont
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        color: Kirigami.Theme.disabledTextColor
                    }
                    PlasmaComponents3.Label {
                        text: "*"
                        font.family: root.uiFont
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        color: Kirigami.Theme.disabledTextColor
                    }
                    PlasmaComponents3.Label {
                        text: root.tr("partial")
                        font.family: root.uiFont
                        font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                        color: Kirigami.Theme.disabledTextColor
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    visible: root.chartsError !== ""
                    text: root.chartsError
                    font.family: root.uiFont
                    font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                    color: Kirigami.Theme.negativeTextColor
                    wrapMode: Text.WordWrap
                }

                Flickable {
                    id: chartsFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: width
                    contentHeight: chartsContent.implicitHeight
                    clip: true

                    ColumnLayout {
                        id: chartsContent
                        width: chartsFlick.width
                        spacing: Math.round(10 * root.popupScale)

                        Repeater {
                            model: root.selectedChartGroups

                            delegate: ColumnLayout {
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 4

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: providerHeader.implicitHeight + 10
                                    Layout.preferredHeight: implicitHeight
                                    radius: 6
                                    color: modelData.provider === root.chartsFocus
                                        ? Qt.rgba(0.3, 0.6, 1, 0.14) : "transparent"

                                    RowLayout {
                                        id: providerHeader
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 4
                                        spacing: 6

                                        ProviderIconImage {
                                            iconFile: root.providerIcon(modelData.provider)
                                            visible: iconFile !== ""
                                            implicitWidth: Math.max(12, Math.round(20 * root.popupScale * root.popupIconScale))
                                            implicitHeight: implicitWidth
                                            Layout.leftMargin: root.popupIconPadding
                                            Layout.rightMargin: root.popupIconPadding
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        PlasmaComponents3.Label {
                                            Layout.fillWidth: true
                                            text: root.providerName(modelData.provider)
                                            font.family: root.uiFont
                                            font.pixelSize: root.popupProviderPx()
                                            font.weight: Font.DemiBold
                                        }
                                        PlasmaComponents3.Label {
                                            text: modelData.label
                                            font.family: root.uiFont
                                            font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                                            color: Kirigami.Theme.disabledTextColor
                                        }
                                    }
                                }

                                GridLayout {
                                    Layout.fillWidth: true
                                    columns: 1
                                    columnSpacing: Math.round(6 * root.popupScale)
                                    rowSpacing: Math.round(6 * root.popupScale)

                                    Repeater {
                                        model: modelData.charts

                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true
                                            implicitHeight: cardContent.implicitHeight + 14
                                            Layout.preferredHeight: implicitHeight
                                            radius: 8
                                            color: Qt.rgba(1, 1, 1, 0.04)

                                            ColumnLayout {
                                                id: cardContent
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                anchors.top: parent.top
                                                anchors.margins: 7
                                                spacing: 2

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 4

                                                    PlasmaComponents3.Label {
                                                        Layout.fillWidth: true
                                                        text: modelData.title
                                                        elide: Text.ElideRight
                                                        font.family: root.uiFont
                                                        font.pixelSize: root.popupWindowPx()
                                                        font.weight: Font.DemiBold
                                                    }
                                                }

                                                TrendChart {
                                                    Layout.fillWidth: true
                                                    chart: modelData.data
                                                    rangeDays: root.chartsDays
                                                    scale: root.popupScale * 2.0
                                                    fontFamily: root.uiFont
                                                    accent: root.colorFor(modelData.left)
                                                    partialLabel: root.tr("partial")
                                                    resetLabel: root.tr("resets")
                                                }

                                                PlasmaComponents3.Label {
                                                    Layout.fillWidth: true
                                                    visible: modelData.data && modelData.data.total > 0
                                                    text: root.trf("Total %1%", modelData.data ? modelData.data.total : 0)
                                                        + " · "
                                                        + root.trf("Avg %1%/day", modelData.data ? modelData.data.average : 0)
                                                        + (modelData.data && modelData.data.since
                                                            ? " · " + root.trf("since %1", root.shortDate(modelData.data.since))
                                                            : "")
                                                    font.family: root.uiFont
                                                    font.pixelSize: Math.max(14, Math.round(14 * root.popupScale))
                                                    color: Kirigami.Theme.disabledTextColor
                                                    elide: Text.ElideRight
                                                }

                                                PlasmaComponents3.Label {
                                                    Layout.fillWidth: true
                                                    visible: !modelData.data || modelData.data.total <= 0
                                                    text: root.tr("Collecting")
                                                    font.family: root.uiFont
                                                    font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                                                    color: Kirigami.Theme.disabledTextColor
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        PlasmaComponents3.Label {
                            Layout.fillWidth: true
                            visible: root.chartGroups.length === 0
                            text: root.tr("No limits to show")
                            font.family: root.uiFont
                            font.pixelSize: Math.max(13, Math.round(13 * root.popupScale))
                            color: Kirigami.Theme.disabledTextColor
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }

    fullRepresentation: RowLayout {
        spacing: root.windowSectionSpacing

        ColumnLayout {
            id: mainPane
            Layout.fillWidth: true
            Layout.preferredWidth: Math.round(600 * root.popupScale)
            spacing: root.windowSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Kirigami.Icon {
                    source: "speedometer-symbolic"
                    color: root.colorFor(root.panelEntries.length > 0 ? root.panelEntries[0].left : -1)
                    implicitWidth: Math.round(22 * root.popupScale)
                    implicitHeight: Math.round(22 * root.popupScale)
                }

                PlasmaComponents3.Label {
                    text: root.providerTitle
                    font.family: root.uiFont
                    font.pixelSize: root.popupTitlePx()
                    font.weight: Font.Bold
                }

                Item {
                    Layout.fillWidth: true
                }

                PlasmaComponents3.Button {
                    text: root.tr("Activity")
                    icon.name: "view-statistics"
                    font.pixelSize: Math.round(11 * root.popupScale)
                    onClicked: root.openCharts("")
                }
            }

            Rectangle {
                visible: !root.autoRefresh
                Layout.fillWidth: true
                implicitHeight: autoRefreshBanner.implicitHeight + 16
                Layout.preferredHeight: implicitHeight
                radius: 8
                color: Qt.rgba(1, 1, 0.4, 0.10)

                RowLayout {
                    id: autoRefreshBanner
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: 8
                    spacing: 6

                    Kirigami.Icon {
                        source: "media-playback-pause-symbolic"
                        color: Kirigami.Theme.neutralTextColor
                        implicitWidth: Math.round(16 * root.popupScale)
                        implicitHeight: Math.round(16 * root.popupScale)
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: (root.data && root.data.connections && root.data.connections.length > 0)
                            ? root.tr("Automatic tracking is off. Showing the last saved data.")
                            : root.tr("Automatic tracking is off. Press Refresh to load data.")
                        wrapMode: Text.WordWrap
                        font.family: root.uiFont
                        font.pixelSize: Math.round(11 * root.popupScale)
                        color: Kirigami.Theme.neutralTextColor
                    }
                }
            }

            Repeater {
                model: root.windowEntries

                delegate: ColumnLayout {
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.topMargin: index > 0 ? root.windowSectionSpacing : 0
                    spacing: 4

                    Rectangle {
                        visible: index > 0 && root.windowSeparator
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: Qt.rgba(1, 1, 1, 0.08)
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        ProviderIconImage {
                            iconFile: root.providerIcon(modelData.provider)
                            visible: iconFile !== ""
                            implicitWidth: Math.max(10, Math.round(16 * root.popupScale * root.popupIconScale))
                            implicitHeight: implicitWidth
                            Layout.leftMargin: root.popupIconPadding
                            Layout.rightMargin: root.popupIconPadding
                            Layout.alignment: Qt.AlignVCenter
                        }

                        PlasmaComponents3.Label {
                            Layout.fillWidth: true
                            text: root.providerName(modelData.provider) + " · " + modelData.label
                            elide: Text.ElideRight
                            font.family: root.uiFont
                            font.pixelSize: root.popupProviderPx()
                            font.weight: Font.DemiBold
                            color: Kirigami.Theme.disabledTextColor
                        }

                        PlasmaComponents3.Label {
                            visible: root.connectionUpdatedText(modelData.checkedAt) !== ""
                            text: root.trf("Updated %1", root.connectionUpdatedText(modelData.checkedAt))
                            font.family: root.uiFont
                            font.pixelSize: root.popupUpdatedPx()
                            color: Kirigami.Theme.disabledTextColor
                        }

                        PlasmaComponents3.ToolButton {
                            icon.name: "view-statistics"
                            implicitWidth: Math.round(22 * root.popupScale)
                            implicitHeight: Math.round(22 * root.popupScale)
                            onClicked: root.openCharts(modelData.id)
                            PlasmaComponents3.ToolTip.text: root.tr("Show activity")
                            PlasmaComponents3.ToolTip.visible: hovered
                        }

                        PlasmaComponents3.ToolButton {
                            visible: root.providerRefresh
                            icon.name: "view-refresh"
                            implicitWidth: Math.round(22 * root.popupScale)
                            implicitHeight: Math.round(22 * root.popupScale)
                            onClicked: runner.refreshProvider(modelData.provider)
                            PlasmaComponents3.ToolTip.text: root.tr("Refresh this provider")
                            PlasmaComponents3.ToolTip.visible: hovered
                        }
                    }

                    Repeater {
                        model: modelData.windows

                        delegate: QuotaCard {
                            required property var modelData
                            Layout.fillWidth: true
                            title: root.windowTitleFor(modelData.provider, modelData.key, false)
                            value: root.shownValue(modelData.left)
                            resetText: root.resetText(modelData, false)
                            accent: root.colorFor(modelData.left)
                            fontFamily: root.uiFont
                            scale: root.popupScale
                            cardHeight: root.windowCardHeight
                            padding: root.windowPadding
                            barHeight: root.windowBarHeight
                            radius: root.windowCardRadius
                            valueWeight: root.weightFor(Plasmoid.configuration.windowValueWeight)
                            titleWeight: root.weightFor(Plasmoid.configuration.windowTitleWeight)
                            titlePx: root.popupWindowPx()
                            valuePx: root.popupValuePx()
                            resetPx: root.popupResetPx()
                            opacity: root.stale ? 0.65 : 1
                        }
                    }
                }
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: root.windowEntries.length === 0 && (root.autoRefresh || root.lastError !== "")
                text: root.lastError || root.tr("no data")
                font.family: root.uiFont
                font.pixelSize: Math.round(11 * root.popupScale)
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.WordWrap
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: root.paused && root.autoRefresh
                text: root.tr("Auto-check stopped: the provider rejected the key or session. Press Refresh; if that does not help, update the key or sign in again.")
                font.family: root.uiFont
                font.pixelSize: Math.round(11 * root.popupScale)
                color: Kirigami.Theme.neutralTextColor
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                visible: root.autoRefresh && root.pausedConnections.length > 0

                Repeater {
                    model: root.pausedConnections

                    delegate: PlasmaComponents3.Button {
                        required property var modelData
                        Layout.fillWidth: true
                        text: root.connectionLabel(modelData) + " · "
                            + (modelData.provider === "openai"
                                ? root.tr("Sign in again") : root.tr("Open settings"))
                        font.pixelSize: Math.round(12 * root.popupScale)
                        enabled: !root.loginBusy
                        onClicked: {
                            if (modelData.provider === "openai") {
                                root.startChatGptLogin();
                            } else {
                                root.openSettings();
                            }
                        }
                    }
                }
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: root.loginBusy
                text: root.tr("Waiting for browser sign-in...")
                font.family: root.uiFont
                font.pixelSize: Math.round(11 * root.popupScale)
                color: Kirigami.Theme.neutralTextColor
                wrapMode: Text.WordWrap
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: root.loginError !== ""
                text: root.loginError
                font.family: root.uiFont
                font.pixelSize: Math.round(11 * root.popupScale)
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Item {
                    Layout.fillWidth: true
                }

                PlasmaComponents3.Label {
                    visible: root.nextTryText() !== ""
                    text: root.nextTryText()
                    font.family: root.uiFont
                    font.pixelSize: Math.round(11 * root.popupScale)
                    color: Kirigami.Theme.disabledTextColor
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                PlasmaComponents3.Button {
                    Layout.fillWidth: true
                    text: root.tr("Refresh")
                    icon.name: "view-refresh"
                    font.pixelSize: Math.round(13 * root.popupScale)
                    onClicked: runner.refresh(true)
                }

                PlasmaComponents3.Button {
                    Layout.fillWidth: true
                    text: root.tr("Settings")
                    icon.name: "configure"
                    font.pixelSize: Math.round(13 * root.popupScale)
                    onClicked: root.openSettings()
                }
            }

        }



    }
}
