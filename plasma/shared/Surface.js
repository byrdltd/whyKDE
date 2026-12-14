.pragma library

// Shared math that keeps colors readable on their background. Colors are [r, g, b] arrays (0..1).
// Thresholds: text 4.5:1, graphics (bars, icons, dots) 3:1.

// Background of the popup cards: the text color over the window background at this ratio.
// Card.qml paints it; the color math finds the real background with it.
var cardTint = 0.045;

// Top color (Qt color) over bottom color (Qt color) at opacity a -> [r, g, b]
function blend(top, bottom, a) {
    return [top.r * a + bottom.r * (1 - a), top.g * a + bottom.g * (1 - a), top.b * a + bottom.b * (1 - a)];
}

function mix(top, bottom, a) {
    return [top[0] * a + bottom[0] * (1 - a), top[1] * a + bottom[1] * (1 - a), top[2] * a + bottom[2] * (1 - a)];
}

function luminance(c) {
    function ch(v) { return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }
    return 0.2126 * ch(c[0]) + 0.7152 * ch(c[1]) + 0.0722 * ch(c[2]);
}

function contrast(a, b) {
    var x = luminance(a), y = luminance(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}

// Color channels and opacity reach the screen as 8 bits (0..255). Thresholds are checked on the rounded
// value: otherwise a color pulled exactly to the threshold drops just below it once rounded (4.50 -> 4.49).
function q8(v) { return Math.round(v * 255) / 255 }
function quantize(c) { return [q8(c[0]), q8(c[1]), q8(c[2])] }

// Brought to at least `min` contrast keeping its hue: darker on light backgrounds, lighter on dark ones.
// A color that is already readable comes back unchanged.
function readableOn(rgb, bg, min) {
    var light = luminance(bg) > 0.18;
    var c = rgb;
    for (var t = 0; contrast(quantize(c), bg) < min && t < 1; t += 0.02)
        c = light ? [rgb[0] * (1 - t), rgb[1] * (1 - t), rgb[2] * (1 - t)]
                  : [rgb[0] + (1 - rgb[0]) * t, rgb[1] + (1 - rgb[1]) * t, rgb[2] + (1 - rgb[2]) * t];
    // An unchanged readable color returns as is; a pulled one returns rounded, as it will reach the screen
    return contrast(c, bg) >= min ? c : quantize(c);
}

// Opacity of semi-transparent text: the wanted value, raised until it passes `min` contrast on its background
function textOpacity(fg, bg, wanted, min) {
    var o = wanted;
    while (o < 1 && contrast(mix(fg, bg, q8(o)), bg) < min) o = Math.min(1, o + 0.01);
    return o;
}
