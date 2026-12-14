pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQC

KCM.SimpleKCM {
    id: page

    // ---- Saved settings ----
    property string cfg_itemOrder
    property bool cfg_showWeather
    property bool cfg_showClock
    property bool cfg_showCalendar
    property alias cfg_scale: look.scaleValue
    property alias cfg_spacing: look.spacingValue
    property alias cfg_textOpacity: look.textOpacityValue
    property alias cfg_fontWeight: look.fontWeightIndex
    property alias cfg_showSeparators: look.separators
    property alias cfg_hoverHighlight: look.hoverHighlight
    property alias cfg_showWeatherIcon: wIconS.checked
    property alias cfg_showTemperature: wTempS.checked
    property alias cfg_monoWeatherIcon: wMonoS.checked
    property alias cfg_showSeconds: secS.checked
    property alias cfg_badgeStyle: badgeC.currentIndex
    property alias cfg_useSystemAccent: sysAccentS.checked
    property alias cfg_accentColor: accentB.color
    property alias cfg_accentStrength: strengthS.value
    // For the preview's weather: place and last response (read only here, edited elsewhere)
    property string cfg_placeName
    property real cfg_latitude
    property real cfg_longitude
    property string cfg_cachedWeather
    property int cfg_units
    property string cfg_holidayCountry

    readonly property var known: ["weather", "clock", "calendar"]
    readonly property var names: ({ weather: Tr.i18nc("@label panel item", "Weather"), clock: Tr.i18nc("@label panel item", "Clock"), calendar: Tr.i18nc("@label panel item", "Calendar") })
    readonly property var order: {
        var o = String(cfg_itemOrder).split(",").map(function (s) { return s.trim() })
                    .filter(function (s, i, all) { return known.indexOf(s) >= 0 && all.indexOf(s) === i });
        known.forEach(function (n) { if (o.indexOf(n) < 0) o.push(n) });
        return o;
    }
    function move(i, dir) {
        var o = order.slice(), j = i + dir;
        if (j < 0 || j >= o.length) return;
        var t = o[i]; o[i] = o[j]; o[j] = t;
        cfg_itemOrder = o.join(",");
    }
    readonly property var shown: ({ weather: cfg_showWeather, clock: cfg_showClock, calendar: cfg_showCalendar })
    function setShown(n, v) {
        if (n === "weather") cfg_showWeather = v;
        else if (n === "clock") cfg_showClock = v;
        else cfg_showCalendar = v;
    }

    // The Corner-specific part of a preset (size and text are in PanelLook.applyPreset)
    function applyPresetExtras(p) {
        var v = {
            minimal:  { mono: true,  b: 2, st: 55 },
            balanced: { mono: false, b: 0, st: 75 },
            bold:     { mono: false, b: 1, st: 100 }
        }[p];
        cfg_monoWeatherIcon = v.mono; cfg_badgeStyle = v.b; cfg_accentStrength = v.st;
    }

    // ---- Live preview data ----
    QtObject {
        id: live
        property string itemOrder: page.cfg_itemOrder
        property bool showWeather: page.cfg_showWeather
        property bool showClock: page.cfg_showClock
        property bool showCalendar: page.cfg_showCalendar
        property int scale: page.cfg_scale
        property int spacing: page.cfg_spacing
        property int textOpacity: page.cfg_textOpacity
        property int fontWeight: page.cfg_fontWeight
        property bool showSeparators: page.cfg_showSeparators
        property bool hoverHighlight: page.cfg_hoverHighlight
        property bool showWeatherIcon: page.cfg_showWeatherIcon
        property bool showTemperature: page.cfg_showTemperature
        property bool monoWeatherIcon: page.cfg_monoWeatherIcon
        property bool showSeconds: page.cfg_showSeconds
        property int badgeStyle: page.cfg_badgeStyle
        property int accentStrength: page.cfg_accentStrength
        property int refreshMinutes: 60
        property string placeName: page.cfg_placeName
        property real latitude: page.cfg_latitude
        property real longitude: page.cfg_longitude
        property string cachedWeather: page.cfg_cachedWeather
        property int units: page.cfg_units
        property string holidayCountry: page.cfg_holidayCountry
    }
    Data {
        id: previewData
        objectName: "previewData"             // found by tests/tst_config.qml
        cfg: live
        accent: page.cfg_useSystemAccent ? Kirigami.Theme.highlightColor : page.cfg_accentColor
    }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        // ---- Preview ----
        PanelPreview {
            view: Component { CompactView { d: previewData } }
        }

        // ---- Presets ----
        PresetSection {
            objectName: "presets"                 // tests/tst_config.qml
            description: Tr.i18nc("@info", "Changes the size, text and calendar page settings together; you can fine-tune each one afterwards.")
            onChosen: name => { look.applyPreset(name); page.applyPresetExtras(name) }
        }

        // ---- Items ----
        OrderChips {
            objectName: "items"
            order: page.order
            names: page.names
            shown: page.shown
            onToggled: (itemId, on) => page.setShown(itemId, on)
            onMoved: (index, dir) => page.move(index, dir)
            sample: Component {
                Item {
                    id: sample
                    property string itemId
                    Kirigami.Icon {
                        visible: sample.itemId === "weather"
                        anchors.centerIn: parent
                        source: previewData.weatherIcon
                        width: parent.height; height: width
                    }
                    Text {
                        visible: sample.itemId === "clock"
                        anchors.centerIn: parent
                        text: previewData.timeText
                        color: Kirigami.Theme.textColor
                        font.pixelSize: parent.height * 0.62
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                    }
                    Badge {
                        visible: sample.itemId === "calendar"
                        anchors.centerIn: parent
                        size: parent.height
                        month: previewData.monthShort
                        day: previewData.now.getDate()
                        style: page.cfg_badgeStyle
                        accent: previewData.accent
                        accentStrength: page.cfg_accentStrength / 100
                        fg: Kirigami.Theme.textColor
                    }
                }
            }
        }

        // ---- Size and text ----
        PanelLook { id: look }

        // ---- Weather and clock ----
        SettingsSection {
            title: Tr.i18nc("@title:group", "Weather and clock")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Weather icon")
                enabled: page.cfg_showWeather
                QQC2.Switch { id: wIconS; enabled: !checked || wTempS.checked }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Temperature")
                enabled: page.cfg_showWeather
                QQC2.Switch { id: wTempS; enabled: !checked || wIconS.checked }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Monochrome icon")
                description: Tr.i18nc("@info", "Drawn in the text color instead of in color.")
                enabled: page.cfg_showWeather && wIconS.checked
                QQC2.Switch { id: wMonoS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Seconds")
                enabled: page.cfg_showClock
                QQC2.Switch { id: secS }
            }
        }

        // ---- Calendar page ----
        SettingsSection {
            title: Tr.i18nc("@title:group", "Calendar page and accent color")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Page style")
                enabled: page.cfg_showCalendar
                QQC2.ComboBox {
                    id: badgeC
                    model: [Tr.i18nc("@item:inlistbox page style", "Dark"), Tr.i18nc("@item:inlistbox page style", "Light"), Tr.i18nc("@item:inlistbox page style", "Outline only")]
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                }
            }
            SettingRow {
                title: Tr.i18nc("@label", "System accent color")
                description: Tr.i18nc("@info", "When off, the color below is used. It also colors today in the popup.")
                QQC2.Switch { id: sysAccentS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Custom color")
                enabled: !sysAccentS.checked
                KQC.ColorButton { id: accentB; dialogTitle: Tr.i18nc("@title:window", "Accent color") }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Accent strength")
                ConfigSlider { id: strengthS; from: 30; to: 100 }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }
}
