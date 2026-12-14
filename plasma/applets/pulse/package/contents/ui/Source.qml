pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "Discovery.js" as Discovery

// Real sensors (the KDE sensor service). Loaded only while Data.autoRefresh is on.
// Network: the configured interface or the sum of all interfaces (network/all).
// The GPU is picked by the largest video memory, not by index (an integrated GPU may be present too);
// the RAM temperature is the highest of all DDR5 module sensors (spd5118).
Item {
    id: k

    // Must be given at creation: sensors send their first value at once and a d assigned later misses it
    required property var d
    readonly property int rate: d.cfg ? Math.max(250, d.cfg.updateMs) : 1000
    readonly property string configuredGpu: d.cfg ? String(d.cfg.gpuSensor || "") : ""
    readonly property string netBase: Discovery.netBase(d.cfg ? String(d.cfg.netInterface || "") : "")

    // Found in the sensor tree
    property var gpuBases: []                // "gpu/gpu0", "gpu/gpu1", …
    property var ramTempIds: []              // "lmsensors/spd5118-…/temp1", …
    property var vram: ({})                  // base -> total memory (bytes)
    readonly property string gpuBase: Discovery.pickGpu(vram, configuredGpu)

    // ---- Discovery ----
    Sensors.SensorTreeModel { id: tree }
    readonly property int sensorIdRole: Qt.UserRole + 1     // SensorTreeModel.SensorId

    function walk(parentIndex, depth, out) {
        var n = tree.rowCount(parentIndex);
        for (let i = 0; i < n; i++) {
            let ix = tree.index(i, 0, parentIndex);
            let id = tree.data(ix, sensorIdRole);
            if (id) out.push(String(id));
            if (depth < 4) walk(ix, depth + 1, out);
        }
        return out;
    }
    function discover() {
        var found = Discovery.classify(walk(undefined, 0, []));
        if (found.gpus.join() !== gpuBases.join()) gpuBases = found.gpus;
        if (found.rams.join() !== ramTempIds.join()) ramTempIds = found.rams;
        if (found.nets.join() !== d.netChoices.join()) d.netChoices = found.nets;
    }
    // The tree fills over time: discovery runs again shortly after rows are added
    Timer { id: rediscover; interval: 400; onTriggered: k.discover() }
    Connections {
        target: tree
        function onRowsInserted() { rediscover.restart() }
        function onModelReset() { rediscover.restart() }
    }
    Component.onCompleted: rediscover.start()

    Instantiator {
        model: k.gpuBases
        delegate: Sensors.Sensor {
            id: vramSensor
            required property string modelData
            sensorId: modelData + "/totalVram"
            onValueChanged: {
                var v = Object.assign({}, k.vram);
                v[vramSensor.modelData] = Number(vramSensor.value) || 0;
                k.vram = v;
            }
        }
    }
    // Names for the GPU choice on the settings page
    property var gpuNames: ({})
    Instantiator {
        model: k.gpuBases
        delegate: Sensors.Sensor {
            id: nameSensor
            required property string modelData
            sensorId: modelData + "/name"
            onValueChanged: {
                var n = Object.assign({}, k.gpuNames);
                n[nameSensor.modelData] = String(nameSensor.value || "");
                k.gpuNames = n;
                k.d.gpuChoices = k.gpuBases.map(function (b) { return { id: b, name: k.gpuNames[b] || b } });
            }
        }
    }

    // ---- Readings ----
    Sensors.Sensor { id: cpuUsageSensor; sensorId: "cpu/all/usage"; updateRateLimit: k.rate
                     onValueChanged: k.d.cpuUsage = k.d.usageOrNaN(cpuUsageSensor.value) }
    Sensors.Sensor { id: cpuTempSensor; sensorId: "cpu/all/maximumTemperature"; updateRateLimit: k.rate
                     onValueChanged: k.d.cpuTemp = k.d.tempOrNaN(cpuTempSensor.value) }
    Sensors.Sensor { id: ramUsageSensor; sensorId: "memory/physical/usedPercent"; updateRateLimit: k.rate
                     onValueChanged: k.d.ramUsage = k.d.usageOrNaN(ramUsageSensor.value) }
    Sensors.Sensor { id: gpuUsageSensor; sensorId: k.gpuBase ? k.gpuBase + "/usage" : ""; updateRateLimit: k.rate
                     onValueChanged: k.d.gpuUsage = k.d.usageOrNaN(gpuUsageSensor.value) }
    Sensors.Sensor { id: gpuTempSensor; sensorId: k.gpuBase ? k.gpuBase + "/temperature" : ""; updateRateLimit: k.rate
                     onValueChanged: k.d.gpuTemp = k.d.tempOrNaN(gpuTempSensor.value) }
    Sensors.Sensor { id: gpuNameSensor; sensorId: k.gpuBase ? k.gpuBase + "/name" : ""
                     onValueChanged: k.d.gpuName = String(gpuNameSensor.value || "") }

    // Popup details; a 0 in the first reading counts as no data
    Sensors.Sensor { id: cpuFreqSensor; sensorId: "cpu/all/averageFrequency"; updateRateLimit: k.rate
                     onValueChanged: k.d.cpuFreq = k.d.positiveOrNaN(Number(cpuFreqSensor.value)) }
    Sensors.Sensor { id: ramUsedSensor; sensorId: "memory/physical/used"; updateRateLimit: k.rate
                     onValueChanged: k.d.ramUsed = k.d.positiveOrNaN(Number(ramUsedSensor.value)) }
    Sensors.Sensor { id: ramTotalSensor; sensorId: "memory/physical/total"
                     onValueChanged: k.d.ramTotal = k.d.positiveOrNaN(Number(ramTotalSensor.value)) }
    Sensors.Sensor { id: gpuFreqSensor; sensorId: k.gpuBase ? k.gpuBase + "/coreFrequency" : ""; updateRateLimit: k.rate
                     onValueChanged: k.d.gpuFreq = k.d.positiveOrNaN(Number(gpuFreqSensor.value)) }
    Sensors.Sensor { id: gpuPowerSensor; sensorId: k.gpuBase ? k.gpuBase + "/power" : ""; updateRateLimit: k.rate
                     onValueChanged: k.d.gpuPower = k.d.positiveOrNaN(Number(gpuPowerSensor.value)) }
    Sensors.Sensor { id: gpuMemUsedSensor; sensorId: k.gpuBase ? k.gpuBase + "/usedVram" : ""; updateRateLimit: k.rate
                     onValueChanged: k.d.gpuMemUsed = k.d.positiveOrNaN(Number(gpuMemUsedSensor.value)) }
    Sensors.Sensor { id: gpuMemTotalSensor; sensorId: k.gpuBase ? k.gpuBase + "/totalVram" : ""
                     onValueChanged: k.d.gpuMemTotal = k.d.positiveOrNaN(Number(gpuMemTotalSensor.value)) }

    // Network: speed in bytes/s (0 is valid); a 0 in the first reading of a total counts as no data
    Sensors.Sensor { id: netDownSensor; sensorId: k.netBase + "/download"; updateRateLimit: k.rate
                     onValueChanged: k.d.netDown = k.d.rateOrNaN(netDownSensor.value) }
    Sensors.Sensor { id: netUpSensor; sensorId: k.netBase + "/upload"; updateRateLimit: k.rate
                     onValueChanged: k.d.netUp = k.d.rateOrNaN(netUpSensor.value) }
    Sensors.Sensor { id: netTotalDownSensor; sensorId: k.netBase + "/totalDownload"; updateRateLimit: k.rate
                     onValueChanged: k.d.netTotalDown = k.d.positiveOrNaN(Number(netTotalDownSensor.value)) }
    Sensors.Sensor { id: netTotalUpSensor; sensorId: k.netBase + "/totalUpload"; updateRateLimit: k.rate
                     onValueChanged: k.d.netTotalUp = k.d.positiveOrNaN(Number(netTotalUpSensor.value)) }

    // RAM: the highest of the module sensors
    property var ramTemps: ({})
    Instantiator {
        model: k.ramTempIds
        delegate: Sensors.Sensor {
            id: ramSensor
            required property string modelData
            sensorId: modelData
            updateRateLimit: k.rate
            onValueChanged: {
                var t = Object.assign({}, k.ramTemps);
                t[ramSensor.modelData] = k.d.tempOrNaN(Number(ramSensor.value));
                k.ramTemps = t;
                k.d.ramTemp = Discovery.maxOf(t);
            }
        }
    }
}
