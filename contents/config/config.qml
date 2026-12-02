import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "General / Appearance"
        icon: "preferences-desktop-color"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: "Power Management"
        icon: "preferences-system-power-management"
        source: "configPower.qml"
    }
}
