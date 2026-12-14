pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "Http.js" as Http

KCM.SimpleKCM {
    id: page
    property alias cfg_placeName: placeField.text
    property real cfg_latitude
    property real cfg_longitude
    property alias cfg_refreshMinutes: refreshS.value
    property alias cfg_units: unitsC.currentIndex

    property var results: []
    property string status: ""
    property bool busy: false
    // A pending search is cancelled when the page closes (Http.js)
    property var requests: []
    Component.onDestruction: Http.cancelAll(requests)

    function searchFor(q) { query.text = q; search(); }     // for the test page
    function search() {
        var q = query.text.trim();
        if (q.length < 2) { status = Tr.i18nc("@info", "Type at least two letters."); return; }
        busy = true;
        status = "";
        results = [];
        // Place names come back in the language of the system
        var lang = Qt.locale().name.split("_")[0] || "en";
        Http.get(requests, "https://geocoding-api.open-meteo.com/v1/search?count=8&format=json&language="
                 + encodeURIComponent(lang) + "&name=" + encodeURIComponent(q), function (x) {
            page.busy = false;
            if (x.status !== 200) { page.status = Tr.i18nc("@info", "Could not connect."); return; }
            try {
                const r = JSON.parse(x.responseText).results || [];
                page.results = r;
                page.status = r.length ? "" : Tr.i18nc("@info", "No results.");
            } catch (e) { page.status = Tr.i18nc("@info", "Could not read the answer."); }
        });
    }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        SettingsSection {
            title: Tr.i18nc("@title:group", "Chosen place")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Display name")
                description: Tr.i18nc("@info", "The popup shows this name as the place.")
                QQC2.TextField {
                    id: placeField
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Coordinates")
                description: Tr.i18nc("@info", "The weather is fetched for this point.")
                Text {
                    text: page.cfg_latitude.toFixed(4) + ",  " + page.cfg_longitude.toFixed(4)
                    color: Kirigami.Theme.textColor
                    opacity: 0.75
                    font.features: { "tnum": 1 }
                }
            }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Find a place")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "City, district or village")
                QQC2.TextField {
                    id: query
                    placeholderText: Tr.i18nc("@info:placeholder", "e.g. Paris")
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 10
                    onAccepted: page.search()
                }
                QQC2.Button {
                    text: Tr.i18nc("@action:button", "Search")
                    icon.name: "search"
                    enabled: !page.busy
                    onClicked: page.search()
                }
            }
            SettingRow {
                visible: page.busy || page.status.length > 0
                title: page.busy ? Tr.i18nc("@info", "Searching…") : page.status
                QQC2.BusyIndicator {
                    visible: page.busy
                    running: page.busy
                    implicitWidth: Kirigami.Units.iconSizes.smallMedium
                    implicitHeight: implicitWidth
                }
            }
            Repeater {
                model: page.results
                SettingRow {
                    id: result
                    required property var modelData
                    title: modelData.name + (modelData.admin2 && modelData.admin2 !== modelData.name ? ", " + modelData.admin2 : "")
                           + (modelData.admin1 ? ", " + modelData.admin1 : "")
                    description: (modelData.country || "") + "  ·  " + modelData.latitude.toFixed(3) + ", " + modelData.longitude.toFixed(3)
                                 + (modelData.elevation !== undefined ? "  ·  " + Math.round(modelData.elevation) + " m" : "")
                    QQC2.Button {
                        text: Tr.i18nc("@action:button", "Choose")
                        icon.name: "mark-location"
                        onClicked: {
                            page.cfg_latitude = result.modelData.latitude;
                            page.cfg_longitude = result.modelData.longitude;
                            placeField.text = result.modelData.name;
                            page.results = [];
                            page.status = Tr.i18nc("@info %1 is a place", "%1 is chosen. It is saved when you press Apply.", result.modelData.name);
                        }
                    }
                }
            }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Data")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Units")
                description: Tr.i18nc("@info", "Automatic follows the system: °F and mph only where they are the norm.")
                QQC2.ComboBox {
                    id: unitsC
                    model: [Tr.i18nc("@item:inlistbox units", "Automatic"), Tr.i18nc("@item:inlistbox units", "°C, km/h"),
                            Tr.i18nc("@item:inlistbox units", "°F, mph")]
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Refresh the weather")
                description: Tr.i18nc("@info", "Source: Open-Meteo (no key needed). Holidays: Nager.Date.")
                ConfigSlider { id: refreshS; from: 5; to: 60; step: 5; label: function (v) { return Tr.i18ncp("@label refresh interval", "%1 min", "%1 min", v) } }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }
}
