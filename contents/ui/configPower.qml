import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import "i18n.js" as I18n

KCM.SimpleKCM {
    id: powerPage

    property alias cfg_showPowerControlsInPopup: showInPopupCheck.checked

    readonly property string langSetting: Plasmoid.configuration.language || "auto"

    function tr(key) {
        return I18n.tr(powerPage.langSetting, Qt.locale().name, key)
    }

    // Active tab: 0 = AC, 1 = Battery
    property int activeTab: 0
    readonly property string activeProfileKey: activeTab === 0 ? "AC" : "Battery"

    // Live system PowerDevil values
    property bool loaded: false
    property int acLid: 1
    property int acBtn: 16
    property int acScreenOffSec: 600

    property int batLid: 1
    property int batBtn: 16
    property int batScreenOffSec: 300

    property string serviceStatus: "inactive"

    readonly property int curLid: activeTab === 0 ? acLid : batLid
    readonly property int curBtn: activeTab === 0 ? acBtn : batBtn
    readonly property int curScreenOffSec: activeTab === 0 ? acScreenOffSec : batScreenOffSec

    readonly property string scriptPath: {
        var u = Qt.resolvedUrl("../scripts/power-manager.sh").toString()
        if (u.startsWith("file://")) u = decodeURIComponent(u.slice(7))
        return u
    }

    function shellQuote(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'"
    }

    function refreshPowerState() {
        var cmd = "bash " + shellQuote(scriptPath) + " read"
        powerRunner.connectSource(cmd)
    }

    function applyPowerSetting(profile, key, value) {
        var cmd = "bash " + shellQuote(scriptPath) + " set " + profile + " " + key + " " + value
        powerRunner.connectSource(cmd)
    }

    function parsePowerOutput(raw) {
        var line = (raw || "").trim()
        if (!line) return
        var parts = line.split("|")
        if (parts.length < 9) return

        powerPage.acLid = parseInt(parts[0], 10)
        powerPage.acBtn = parseInt(parts[1], 10)
        var acOffEn = (parts[2] === "true")
        var acSec = parseInt(parts[3], 10) || 600
        powerPage.acScreenOffSec = acOffEn ? acSec : 0

        powerPage.batLid = parseInt(parts[4], 10)
        powerPage.batBtn = parseInt(parts[5], 10)
        var batOffEn = (parts[6] === "true")
        var batSec = parseInt(parts[7], 10) || 300
        powerPage.batScreenOffSec = batOffEn ? batSec : 0

        powerPage.serviceStatus = parts[8] || "inactive"
        powerPage.loaded = true
    }

    Plasma5Support.DataSource {
        id: powerRunner
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            if (data["stdout"]) {
                powerPage.parsePowerOutput(data["stdout"])
            }
            disconnectSource(sourceName)
        }
    }

    Component.onCompleted: refreshPowerState()

    readonly property var lidModel: [
        { value: -1, text: tr("lidCustomLockOff") },
        { value: 0,  text: tr("actionDoNothing") },
        { value: 1,  text: tr("actionSleep") },
        { value: 2,  text: tr("actionHibernate") },
        { value: 8,  text: tr("actionShutdown") },
        { value: 32, text: tr("actionLockScreen") },
        { value: 64, text: tr("actionTurnOffScreen") }
    ]

    readonly property var powerBtnModel: [
        { value: 0,  text: tr("actionDoNothing") },
        { value: 1,  text: tr("actionSleep") },
        { value: 2,  text: tr("actionHibernate") },
        { value: 8,  text: tr("actionShutdown") },
        { value: 16, text: tr("actionPromptLogout") },
        { value: 32, text: tr("actionLockScreen") },
        { value: 64, text: tr("actionTurnOffScreen") }
    ]

    function buildScreenOffModel(currentSec) {
        var presets = [0, 60, 120, 180, 300, 600, 900, 1200, 1800, 3600]
        if (currentSec > 0 && presets.indexOf(currentSec) === -1) {
            presets.push(currentSec)
            presets.sort(function(a, b) { return a - b })
        }
        var items = []
        for (var i = 0; i < presets.length; i++) {
            var s = presets[i]
            if (s === 0) {
                items.push({ value: 0, text: tr("screenOffNever") })
            } else if (s % 60 === 0) {
                items.push({ value: s, text: (s / 60) + " " + tr("minutesUnit") })
            } else {
                items.push({ value: s, text: s + " " + tr("secondsUnit") })
            }
        }
        return items
    }

    readonly property var currentScreenOffModel: buildScreenOffModel(curScreenOffSec)

    function indexForValue(modelArr, val) {
        for (var i = 0; i < modelArr.length; i++) {
            if (modelArr[i].value === val) return i
        }
        return 0
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.CheckBox {
                id: showInPopupCheck
                Kirigami.FormData.label: powerPage.tr("popupPowerSectionLabel")
                text: powerPage.tr("showPowerInPopupText")
            }
        }

        // AC / Battery tab switcher
        QQC2.TabBar {
            id: profileTabBar
            Layout.fillWidth: true
            currentIndex: powerPage.activeTab
            onCurrentIndexChanged: powerPage.activeTab = currentIndex

            QQC2.TabButton {
                text: powerPage.tr("tabOnAC")
                icon.name: "battery-charging"
            }
            QQC2.TabButton {
                text: powerPage.tr("tabOnBattery")
                icon.name: "battery-060"
            }
        }

        Kirigami.FormLayout {
            Layout.fillWidth: true
            enabled: powerPage.loaded

            QQC2.ComboBox {
                id: lidCombo
                Kirigami.FormData.label: powerPage.tr("lidActionLabel")
                Layout.fillWidth: true
                textRole: "text"
                valueRole: "value"
                model: powerPage.lidModel
                currentIndex: powerPage.indexForValue(powerPage.lidModel, powerPage.curLid)
                onActivated: function(index) {
                    var val = powerPage.lidModel[index].value
                    if (powerPage.activeTab === 0) powerPage.acLid = val
                    else powerPage.batLid = val
                    powerPage.applyPowerSetting(powerPage.activeProfileKey, "lid", val)
                }
            }

            QQC2.ComboBox {
                id: powerBtnCombo
                Kirigami.FormData.label: powerPage.tr("powerBtnActionLabel")
                Layout.fillWidth: true
                textRole: "text"
                valueRole: "value"
                model: powerPage.powerBtnModel
                currentIndex: powerPage.indexForValue(powerPage.powerBtnModel, powerPage.curBtn)
                onActivated: function(index) {
                    var val = powerPage.powerBtnModel[index].value
                    if (powerPage.activeTab === 0) powerPage.acBtn = val
                    else powerPage.batBtn = val
                    powerPage.applyPowerSetting(powerPage.activeProfileKey, "powerbtn", val)
                }
            }

            QQC2.ComboBox {
                id: screenOffCombo
                Kirigami.FormData.label: powerPage.tr("screenOffLabel")
                Layout.fillWidth: true
                textRole: "text"
                valueRole: "value"
                model: powerPage.currentScreenOffModel
                currentIndex: powerPage.indexForValue(powerPage.currentScreenOffModel, powerPage.curScreenOffSec)
                onActivated: function(index) {
                    var val = powerPage.currentScreenOffModel[index].value
                    if (powerPage.activeTab === 0) powerPage.acScreenOffSec = val
                    else powerPage.batScreenOffSec = val
                    powerPage.applyPowerSetting(powerPage.activeProfileKey, "screenoff", val)
                }
            }
        }

        // Info note & service status
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: true
            type: (powerPage.acLid === -1 || powerPage.batLid === -1)
                ? Kirigami.MessageType.Information
                : Kirigami.MessageType.Information
            text: {
                var customActive = (powerPage.acLid === -1 || powerPage.batLid === -1)
                if (customActive) {
                    var statusTxt = powerPage.serviceStatus === "active"
                        ? powerPage.tr("lidServiceActive")
                        : powerPage.tr("lidServiceInactive")
                    return powerPage.tr("lidCustomInfoNote") + " (" + statusTxt + ")"
                }
                return powerPage.tr("powerSyncNote")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Item { Layout.fillWidth: true }
            QQC2.Button {
                text: powerPage.tr("refreshFromSystemBtn")
                icon.name: "view-refresh"
                onClicked: powerPage.refreshPowerState()
            }
        }
    }
}
