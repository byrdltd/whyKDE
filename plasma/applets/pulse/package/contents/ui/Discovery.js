.pragma library

// Sensor discovery: sorts the names from the sensor service's tree. Not tied to the service; tested.

// GPU bases ("gpu/gpu0"), DDR5 module temperature sensors and network interfaces ("enp3s0";
// the sum of all interfaces, "all", is a separate choice and stays out of the list)
function classify(ids) {
    var gpus = [], rams = [], nets = [];
    ids.forEach(function (id) {
        var g = /^(gpu\/gpu\d+)\/totalVram$/.exec(id);
        if (g) gpus.push(g[1]);
        if (/^lmsensors\/spd5118[^\/]*\/temp1$/.test(id)) rams.push(id);
        var n = /^network\/([^\/]+)\/download$/.exec(id);
        if (n && n[1] !== "all") nets.push(n[1]);
    });
    return { gpus: gpus, rams: rams, nets: nets };
}

// Base of the network sensors: the chosen interface or the sum of all interfaces
function netBase(iface) { return "network/" + (iface ? iface : "all") }

// A sensor chosen by hand, otherwise the GPU with the largest video memory (leaves an integrated GPU out)
function pickGpu(vram, configured) {
    if (configured) return configured;
    var best = "", most = -1;
    for (var b in vram) if (vram[b] > most) { most = vram[b]; best = b }
    return best;
}

// The highest of several sensors; NaN when there is none
function maxOf(values) {
    var hi = NaN;
    for (var k in values) {
        var v = values[k];
        if (!isNaN(v) && (isNaN(hi) || v > hi)) hi = v;
    }
    return hi;
}
