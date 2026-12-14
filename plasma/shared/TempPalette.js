.pragma library

// Temperature color (Corner's air temperature and Pulse's device temperature speak the same language).
// Raw color [r, g, b] by °C: cold blue, mild yellow, hot orange-red
var stops = [
    [-10, [0.55, 0.75, 1.00]],
    [  0, [0.35, 0.78, 0.98]],
    [ 10, [0.39, 0.84, 0.80]],
    [ 18, [1.00, 0.84, 0.04]],
    [ 26, [1.00, 0.62, 0.04]],
    [ 34, [1.00, 0.27, 0.23]]
];

function tempRgb(t) {
    if (t <= stops[0][0]) return stops[0][1];
    for (var i = 1; i < stops.length; i++) {
        if (t <= stops[i][0]) {
            var a = stops[i - 1], b = stops[i];
            var k = (t - a[0]) / (b[0] - a[0]);
            return [a[1][0] + (b[1][0] - a[1][0]) * k,
                    a[1][1] + (b[1][1] - a[1][1]) * k,
                    a[1][2] + (b[1][2] - a[1][2]) * k];
        }
    }
    return stops[stops.length - 1][1];
}
