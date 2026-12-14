import QtQuick

// Pulse's data layer. Not tied to Plasma: tests and previews set the values directly.
// With autoRefresh on, real sensors come from Source.qml (the KDE sensor service, ksystemstats).
Item {
    id: d

    property var cfg                         // Plasmoid.configuration or a test object
    property bool autoRefresh: true

    // Readings. NaN: no data yet (loading, or the sensor was not found).
    property real cpuUsage: NaN
    property real cpuTemp: NaN
    property real gpuUsage: NaN
    property real gpuTemp: NaN
    property real ramUsage: NaN
    property real ramTemp: NaN
    property string gpuName: ""
    // Popup details: frequency in MHz, power in W, memory in bytes
    property real cpuFreq: NaN
    property real gpuFreq: NaN
    property real gpuPower: NaN
    property real gpuMemUsed: NaN
    property real gpuMemTotal: NaN
    property real ramUsed: NaN
    property real ramTotal: NaN
    // Network: speed in bytes/s, totals in bytes (since the interface came up)
    property real netDown: NaN
    property real netUp: NaN
    property real netTotalDown: NaN
    property real netTotalUp: NaN

    // What the sensor service offers, for the choices on the settings page (written by Source)
    property var gpuChoices: []              // [{ id: "gpu/gpu0", name: "…" }, …]
    property var netChoices: []              // ["enp3s0", …]

    // Usage history: every sampleMs, at most historySize samples (the last 2 minutes)
    readonly property int historySize: 60
    readonly property int sampleMs: 2000
    property var history: ({ cpu: [], gpu: [], ram: [], net: [] })
    // The network curve is scaled to its peak, at least 1 Mbit/s so that idle traffic does not reach the top
    readonly property real netScaleFloor: 125000

    // The first reading of a temperature sensor is 0; a real part is never at 0 °C, so it counts as no data
    function tempOrNaN(v) { return (v === undefined || v === null || isNaN(v) || v <= 0) ? NaN : v }
    // Frequency, power and memory also read 0 at first; a working part never does
    function positiveOrNaN(v) { return (v === undefined || v === null || isNaN(v) || v <= 0) ? NaN : v }
    function usageOrNaN(v) { return (v === undefined || v === null || isNaN(v)) ? NaN : Math.max(0, Math.min(100, v)) }
    // Speed: 0 is a valid value (idle)
    function rateOrNaN(v) { return (v === undefined || v === null || isNaN(v)) ? NaN : Math.max(0, Number(v)) }

    // ---- Formatting (decimal separator and percent sign of the system locale) ----
    readonly property var loc: Qt.locale()
    function fixed(v, digits) { return Number(v).toLocaleString(loc, "f", digits) }
    function percent(v) { return isNaN(v) ? "–" : Tr.i18nc("@label percent value", "%1%", Math.round(v)) }
    function degrees(v) { return isNaN(v) ? "–" : Math.round(v) + "°" }
    function ghz(mhz) { return isNaN(mhz) ? "–" : fixed(mhz / 1000, 2) + " GHz" }
    function watt(w) { return isNaN(w) ? "–" : Math.round(w) + " W" }
    function gib(used, total) {
        if (isNaN(used) || isNaN(total)) return "–";
        var g = 1024 * 1024 * 1024;
        return fixed(used / g, 1) + " / " + fixed(total / g, 1) + " GiB";
    }
    // Three significant digits, thousand steps: 720 · 1.24 · 23.5 · 184. The widest number is "88.8".
    function threeDigits(v) { return fixed(v, v >= 99.95 ? 0 : (v >= 9.995 ? 1 : 2)) }
    function scaled(v, units) {
        var i = 0;
        while (v >= 999.5 && i < units.length - 1) { v /= 1000; i++ }
        return [i === 0 ? String(Math.round(v)) : threeDigits(v), units[i]];
    }
    // Speed: [number, unit]; the unit is bytes or bits by the setting. Without data ["–", ""].
    readonly property var byteRates: [Tr.i18nc("@label speed unit", "B/s"), Tr.i18nc("@label speed unit", "KB/s"),
                                      Tr.i18nc("@label speed unit", "MB/s"), Tr.i18nc("@label speed unit", "GB/s")]
    readonly property var bitRates: [Tr.i18nc("@label speed unit", "bit/s"), Tr.i18nc("@label speed unit", "Kbit/s"),
                                     Tr.i18nc("@label speed unit", "Mbit/s"), Tr.i18nc("@label speed unit", "Gbit/s")]
    function speedParts(bps) {
        if (isNaN(bps)) return ["–", ""];
        return (cfg && cfg.netUnit === 1) ? scaled(bps * 8, bitRates) : scaled(bps, byteRates);
    }
    function speed(bps) { var p = speedParts(bps); return p[1] ? p[0] + " " + p[1] : p[0] }
    function amount(b) { if (isNaN(b)) return "–"; var p = scaled(b, ["B", "KB", "MB", "GB", "TB"]); return p[0] + " " + p[1] }
    // The widest unit the panel reserves room for (by the configured unit)
    readonly property string widestRateUnit: (cfg && cfg.netUnit === 1) ? bitRates[2] : byteRates[2]

    function makeDevice(id, name, usage, temp, cool, hot, details) {
        return { id: id, kind: "device", name: name, usage: usage, temp: temp, cool: cool, hot: hot,
                 ready: !isNaN(temp) || !isNaN(usage), details: details, history: history[id] || [] };
    }
    // Network: no temperature; the curve is the download history scaled to 0..100
    function makeNet() {
        var raw = history.net || [], peak = netScaleFloor;
        raw.forEach(function (v) { if (v > peak) peak = v });
        var seen = raw.length ? Math.max.apply(null, raw) : NaN;
        return { id: "net", kind: "net", name: Tr.i18nc("@label device", "Network"), usage: NaN, temp: NaN, cool: 0, hot: 1,
                 down: netDown, up: netUp, ready: !isNaN(netDown),
                 details: [[Tr.i18nc("@label network detail", "Peak"), speed(seen)], [Tr.i18nc("@label network detail", "Downloaded"), amount(netTotalDown)],
                           [Tr.i18nc("@label network detail", "Uploaded"), amount(netTotalUp)]],
                 history: raw.map(function (v) { return v / peak * 100 }) };
    }

    // The configured order; unknown names are dropped, missing ones go to the end
    readonly property var knownItems: ["cpu", "gpu", "ram", "net"]
    readonly property var order: {
        var o = String(cfg ? cfg.itemOrder : "").split(",").map(function (s) { return s.trim() })
                    .filter(function (s, i, all) { return knownItems.indexOf(s) >= 0 && all.indexOf(s) === i });
        knownItems.forEach(function (n) { if (o.indexOf(n) < 0) o.push(n) });
        return o;
    }

    // The list the views use: in the configured order, shown items only
    readonly property var devices: {
        if (!cfg) return [];
        var build = {
            cpu: function () { return cfg.showCpu ? makeDevice("cpu", Tr.i18nc("@label device", "CPU"), cpuUsage, cpuTemp, cfg.cpuCool, cfg.cpuHot,
                                                                 [[Tr.i18nc("@label device detail", "Frequency"), ghz(cpuFreq)]]) : null },
            gpu: function () { return cfg.showGpu ? makeDevice("gpu", gpuName || Tr.i18nc("@label device", "GPU"), gpuUsage, gpuTemp, cfg.gpuCool, cfg.gpuHot,
                                                                 [[Tr.i18nc("@label device detail", "Power"), watt(gpuPower)], [Tr.i18nc("@label device detail", "Memory"), gib(gpuMemUsed, gpuMemTotal)],
                                                                  [Tr.i18nc("@label device detail", "Frequency"), ghz(gpuFreq)]]) : null },
            ram: function () { return cfg.showRam ? makeDevice("ram", Tr.i18nc("@label device", "Memory"), ramUsage, ramTemp, cfg.ramCool, cfg.ramHot,
                                                                 [[Tr.i18nc("@label device detail", "Used"), gib(ramUsed, ramTotal)]]) : null },
            net: function () { return cfg.showNet ? makeNet() : null }
        };
        return order.map(function (n) { return build[n]() }).filter(function (x) { return x !== null });
    }

    // The current value joins the history; without data the sample is skipped (loading never writes zeros)
    function sample() {
        var now = { cpu: cpuUsage, gpu: gpuUsage, ram: ramUsage, net: netDown }, h = {};
        for (let id in now) {
            let list = (history[id] || []).slice();
            if (!isNaN(now[id])) list.push(now[id]);
            h[id] = list.length > historySize ? list.slice(list.length - historySize) : list;
        }
        history = h;
    }
    Timer { interval: d.sampleMs; running: d.autoRefresh; repeat: true; onTriggered: d.sample() }

    // d is given at creation (Source.d is required); not loaded while inactive
    Loader {
        active: d.autoRefresh
        Component.onCompleted: setSource("Source.qml", { d: d })
    }
}
