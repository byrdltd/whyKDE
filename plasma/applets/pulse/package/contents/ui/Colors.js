.pragma library
.import "Surface.js" as Surface
.import "TempPalette.js" as TempPalette

// Color of a device temperature: between the cool and hot thresholds it maps to Corner's -10..34 °C
// palette (both widgets speak the same color language), then it is made readable on its background.

// 0 (cool) .. 1 (hot)
function ratio(temp, cool, hot) {
    if (hot <= cool) return temp >= hot ? 1 : 0;
    return Math.max(0, Math.min(1, (temp - cool) / (hot - cool)));
}

// Device temperature -> a color readable on the background [r, g, b]; without min the graphics threshold (3:1)
function tempRgb(temp, cool, hot, bg, min) {
    return Surface.readableOn(TempPalette.tempRgb(-10 + ratio(temp, cool, hot) * 44), bg, min === undefined ? 3 : min);
}
