import QtQuick
import org.kde.plasma.configuration 2.0

import "../ui/translations-ru.js" as Translations

ConfigModel {
    ConfigCategory {
        name: {
            var language = Plasmoid.configuration.uiLanguage || "auto";
            if (language === "en") return "Settings";
            if (language === "ru") return Translations.table["Settings"] || "Settings";
            return i18n("Settings");
        }
        icon: "configure"
        source: "configGeneral.qml"
    }
}
