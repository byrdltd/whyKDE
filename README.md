<p align="center"><img src="assets/icon-256.png" alt="" width="96"></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/panel-dark.png">
    <img src="assets/panel-light.png" alt="Pulse and Corner on a KDE Plasma panel" width="766">
  </picture>
</p>

<p align="center">
  <i>Small, careful additions to the KDE Plasma 6 desktop.</i>
</p>

whyKDE collects two panel widgets and a cursor theme. They follow the system's colors, language and
units, stay readable on light and dark themes, and keep to the panel's thickness instead of
overflowing it.

| | What it is |
|---|---|
| **Corner** | Weather, clock and a calendar page on the panel; forecast, month view and public holidays in the popup. |
| **Pulse** | CPU, GPU, memory and network at a glance: usage, temperature and speed, with a two-minute history in the popup. |
| **Soft Cursor** | A cursor theme with a light fill and a dark outline, in SVG for Wayland and bitmap for X11. |

English and Turkish are included. Every other language falls back to English text while dates,
numbers and units still follow your system.

## Corner

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/corner-popup-dark.png">
    <img src="assets/corner-popup-light.png" alt="Corner's popup: clock, current weather, month calendar, hourly and 7-day forecast" width="703">
  </picture>
</p>

- **Panel:** weather icon and temperature, the time (seconds optional) and a calendar page with the
  month and day. Items can be reordered or hidden; a preset sets size and text in one click.
- **Popup:** large clock and date, current weather with feels-like, humidity and wind, sunrise and
  sunset, a month calendar with week numbers and public holidays, an hourly and a 7-day forecast.
- **Location:** search by city, district or village name; the weather is fetched for its coordinates.
- **Units:** follow the system (°F and mph only where they are the norm) or are set by hand.
- **Holidays:** for the country of the system language, or any two-letter country code.

Weather data comes from [Open-Meteo](https://open-meteo.com) and holidays from
[Nager.Date](https://date.nager.at); neither needs an account or a key. Corner sends Open-Meteo the
chosen coordinates (and, while you search in the settings, the name you type and your language) and Nager.Date the
year and the country code. Nothing else leaves your computer.

## Pulse

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/pulse-popup-dark.png">
    <img src="assets/pulse-popup-light.png" alt="Pulse's popup: a card per device with usage, temperature, a two-minute curve and details" width="396">
  </picture>
</p>

- **Panel:** an icon per device that fills with usage and takes its color from the temperature,
  next to the usage percentage; the network shows the download speed, optionally the upload too.
- **Popup:** one card per device with usage, temperature, the curve of the last two minutes, and
  details: frequency, power, video and system memory, peak speed and transferred totals.
- **Sensors:** read from KDE's own sensor service (`ksystemstats`), nothing is polled by hand. With
  more than one GPU the one with the most memory is chosen; any GPU or network interface can be
  picked instead.
- **Colors:** blue at the cool end, red at the hot end. Set the hot end to your part's maximum
  temperature from its maker.

## Soft Cursor

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/soft-cursor-dark.png">
    <img src="assets/soft-cursor-light.png" alt="All Soft Cursor shapes at 32 px" width="456">
  </picture>
</p>

42 drawn shapes cover every cursor name used by Breeze, Adwaita and the CSS and Wayland
cursor-shape standards. Each shape is a scalable SVG (sharp at any size on Wayland) and an Xcursor
file from 12 to 72 px for X11 applications. The theme inherits from Breeze for anything else.

## Install

Needs KDE Plasma 6. Pulse also needs `ksystemstats` (installed with Plasma on most systems). The
install script needs `gettext` for the translations, and Soft Cursor needs `python-pyside6`.

```bash
git clone https://github.com/byrdltd/whyKDE.git
cd whyKDE
./install.sh            # everything; or: ./install.sh corner pulse soft-cursor
```

Then add **Corner** and **Pulse** to a panel (right-click the panel → *Add Widgets…*) and choose
**Soft Cursor** in *System Settings → Colors & Themes → Cursors*. Running the script again updates
what is installed; Plasma loads a new widget version after you log in again.

To remove them:

```bash
kpackagetool6 -t Plasma/Applet -r com.github.byrdltd.corner
kpackagetool6 -t Plasma/Applet -r com.github.byrdltd.pulse
rm -r ~/.icons/byrdltd-soft-cursor
```

## License

[GPL-3.0-or-later](LICENSE). Pulse's device icons come from [Lucide](https://lucide.dev)
(ISC license, `plasma/applets/pulse/package/contents/icons/LICENSE.lucide`).
