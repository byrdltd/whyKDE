pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property alias cfg_popupScale: scaleS.value
    property alias cfg_popupSeconds: secS.checked
    property alias cfg_showHourly: hourlyS.checked
    property alias cfg_hourCount: hoursS.value
    property alias cfg_showDaily: dailyS.checked
    property alias cfg_showHolidays: holS.checked
    property alias cfg_showWeekNumbers: weekS.checked
    property alias cfg_holidayCountry: countryF.text
    // For the preview's weather: place and last response (read only here, edited elsewhere)
    property string cfg_placeName
    property real cfg_latitude
    property real cfg_longitude
    property string cfg_cachedWeather
    property int cfg_units

    // Live preview (the accent shows in the system color here)
    QtObject {
        id: live
        property int popupScale: page.cfg_popupScale
        property bool popupSeconds: page.cfg_popupSeconds
        property bool showHourly: page.cfg_showHourly
        property int hourCount: page.cfg_hourCount
        property bool showDaily: page.cfg_showDaily
        property bool showHolidays: page.cfg_showHolidays
        property bool showWeekNumbers: page.cfg_showWeekNumbers
        property int accentStrength: 75
        property int refreshMinutes: 60
        property string placeName: page.cfg_placeName
        property real latitude: page.cfg_latitude
        property real longitude: page.cfg_longitude
        property string cachedWeather: page.cfg_cachedWeather
        property int units: page.cfg_units
        property string holidayCountry: page.cfg_holidayCountry
    }
    Data { id: previewData; objectName: "previewData"; cfg: live; accent: Kirigami.Theme.highlightColor }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        PopupPreview {
            view: Component { PopupView { d: previewData } }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "General")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Popup size")
                description: Tr.i18nc("@info", "The size of the window that opens on click.")
                ConfigSlider { id: scaleS; from: 80; to: 140 }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Seconds on the large clock")
                QQC2.Switch { id: secS }
            }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Calendar")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Public holidays")
                description: Tr.i18nc("@info", "Marked on the calendar; the next one is written below it.")
                QQC2.Switch { id: holS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Holiday country")
                description: Tr.i18nc("@info %1 is a two-letter country code", "Two-letter country code. Empty: %1, from the system language.",
                                      previewData.loc.name.split("_")[1] || "–")
                enabled: holS.checked
                QQC2.TextField {
                    id: countryF
                    placeholderText: previewData.loc.name.split("_")[1] || ""
                    maximumLength: 2
                    validator: RegularExpressionValidator { regularExpression: /^[A-Za-z]{0,2}$/ }
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 4
                }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Week numbers")
                QQC2.Switch { id: weekS }
            }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Weather")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Hourly forecast")
                QQC2.Switch { id: hourlyS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Hours shown")
                enabled: hourlyS.checked
                ConfigSlider { id: hoursS; from: 6; to: 12; step: 1; label: function (v) { return Tr.i18ncp("@label number of hours", "%1 hour", "%1 hours", v) } }
            }
            SettingRow {
                title: Tr.i18nc("@label", "7-day forecast")
                QQC2.Switch { id: dailyS }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }
}
