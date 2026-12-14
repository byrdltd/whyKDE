#!/usr/bin/env python3
"""Cursor theme generator: builds an SVG cursor theme (cursors_scalable) from shape definitions
and bitmap cursors (cursors, Xcursor; for X11 applications) from the same SVGs.

Usage: generate.py <target-folder>   (the target must be empty or missing)

The canvas is 32×32 units with nominal size 24: at cursor size 24 one unit is one pixel
(the same layout as Breeze; the extra room is for the shadow and wide shapes). Hotspots are
written in SVG units.

Drawing: every shape is made of groups. The parts of a group are drawn first with a thick
outline (outline color), then with the fill, so overlapping parts share a single outline.
Groups stack in order (like the badge over the arrow). An accent is inner detail drawn in
the outline color over the group's fill (question mark, plus).
"""
import json
import math
import os
import pathlib
import struct
import sys

ID = "byrdltd-soft-cursor"
NAME = "Soft Cursor"
NAME_TR = "İmleç"
CANVAS = 32
NOMINAL = 24
# Bitmap cursor scales (multiples of nominal 24: 12…72 px), the same range as Breeze
SCALES = (0.5, 0.75, 1, 1.25, 1.5, 1.75, 2, 2.5, 3)
FRAME_COUNT = 24      # one full turn of the wait ring
FRAME_MS = 30      # ms

# Style: light fill, thick dark outline, soft shadow
FILL = "#fcfcfc"
OUTLINE = "#1b1e20"
OUTLINE_WIDTH = 1.3          # thickness on one side, units
SHADOW = dict(blur=0.5, opacity=0.25, offset=0.4)


# ---------------------------------------------------------------- helpers

def P(d, round_=0.0, tr=None, rule=None):
    """A path part. round: corner rounding of the fill (units), tr: SVG transform."""
    extra = f' transform="{tr}"' if tr else ""
    extra += f' fill-rule="{rule}"' if rule else ""
    return (f'<path d="{d}"{extra}/>', round_)


def R(x, y, w, h, rx=0.0, tr=None):
    extra = f' transform="{tr}"' if tr else ""
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}"{extra}/>', 0.0)


def C(cx, cy, r):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}"/>', 0.0)


def ring_path(cx, cy, outer, inner):
    """A hollow ring (evenodd)."""
    return (f"M{cx} {cy - outer}a{outer} {outer} 0 1 1 0 {2 * outer}a{outer} {outer} 0 1 1 0 {-2 * outer}z"
            f"M{cx} {cy - inner}a{inner} {inner} 0 1 0 0 {2 * inner}a{inner} {inner} 0 1 0 0 {-2 * inner}z")


def double_arrow(h, head=5.1, spread=5.1, body=1.6):
    """A horizontal double arrow, center (0,0), tips at ±h."""
    a = -h + head
    b = h - head
    return (f"M{-h} 0L{a} {-spread}L{a} {-body}L{b} {-body}L{b} {-spread}L{h} 0"
            f"L{b} {spread}L{b} {body}L{a} {body}L{a} {spread}Z")


def single_arrow(length, head=4.6, spread=4.6, body=1.5):
    """A single arrow with its tip at (0,0), pointing towards -x."""
    return (f"M0 0L{head} {-spread}L{head} {-body}L{length} {-body}L{length} {body}"
            f"L{head} {body}L{head} {spread}Z")


def rotate_point(point, angle, center=(16, 16)):
    """Rotates a point around the center (SVG direction, clockwise)."""
    r = math.radians(angle)
    x, y = point[0] - center[0], point[1] - center[1]
    return (round(center[0] + x * math.cos(r) - y * math.sin(r), 3),
            round(center[1] + x * math.sin(r) + y * math.cos(r), 3))


def group(parts, accent=(), tr=None):
    return dict(parts=list(parts), accent=list(accent), tr=tr)


def shape(groups, hotspot, frames=None, hollow=False):
    """frames: a group list for each animation frame. hollow: the hotspot is in the shape's
    empty middle (ring); the preview check looks for it surrounded by the shape on four
    sides instead of on top of it."""
    return dict(groups=groups, hotspot=hotspot, frames=frames, hollow=hollow)


def rotated(s, angle):
    """Rotates a shape around the canvas center (the hotspot rotates too)."""
    grp = [dict(g, tr=f"rotate({angle} 16 16)" + (" " + g["tr"] if g["tr"] else "")) for g in s["groups"]]
    return shape(grp, rotate_point(s["hotspot"], angle), hollow=s["hollow"])


# ---------------------------------------------------------------- shapes

ARROW = P("M5.2 4L5.2 18.4L9.6 14.6L15.6 14.4Z", round_=1.4)
ARROW_HOT = (5.2, 4)

# Badge: bottom right of the arrow, drawn after it
RX, RY, RR = 20.5, 20.5, 5.0


def badged(accent, badge=None):
    return shape([group([ARROW]), group([badge or C(RX, RY, RR)], accent)], ARROW_HOT)


def stroke(d):
    return (f'<path d="{d}" fill="none" stroke="{OUTLINE}" stroke-width="1.5" '
            f'stroke-linecap="round" stroke-linejoin="round"/>')


def filled(content):
    return content.replace("/>", f' fill="{OUTLINE}"/>', 1)


QUESTION = [stroke(f"M{RX - 1.8} {RY - 1.4}a1.85 1.85 0 1 1 2.6 1.7q-.8.35-.8 1.2v.3"),
        filled(f'<circle cx="{RX}" cy="{RY + 3.3}" r=".9"/>')]
PLUS = [filled(f'<rect x="{RX - 0.8}" y="{RY - 3}" width="1.6" height="6" rx=".5"/>'),
        filled(f'<rect x="{RX - 3}" y="{RY - 0.8}" width="6" height="1.6" rx=".5"/>')]
LINK = [stroke(f"M{RX - 2.5} {RY + 2.6}v-1a2.3 2.3 0 0 1 2.3-2.3h1.4"),
       filled(f'<path d="M{RX + 1.1} {RY - 3.1}l2.4 2.4l-2.4 2.4z"/>')]
MENU = [filled(f'<rect x="{RX - 2.7}" y="{round(RY - 2.6 + i * 2.05, 2)}" width="5.4" height="1.25" rx=".6"/>')
        for i in range(3)]
NO_SMALL = [f'<circle cx="{RX}" cy="{RY}" r="2.9" fill="none" stroke="{OUTLINE}" stroke-width="1.4"/>',
               stroke(f"M{RX - 2} {RY + 2}L{RX + 2} {RY - 2}")]


def arc(cx, cy, r, angle, width):
    """A quarter-turn arc starting at 12 o'clock, rotated by the angle."""
    return (f'<path d="M{cx} {cy - r}a{r} {r} 0 0 1 {r} {r}" fill="none" stroke="{OUTLINE}" '
            f'stroke-width="{width}" stroke-linecap="round" transform="rotate({angle} {cx} {cy})"/>')


def wait_ring():
    frames = []
    for i in range(FRAME_COUNT):
        angle = 360 * i / FRAME_COUNT
        frames.append([group([P(ring_path(16, 16, 8.5, 4.9), rule="evenodd")],
                             [arc(16, 16, 6.7, angle, 1.9)])])
    return shape(frames[0], (16, 16), frames, hollow=True)


def progress():
    frames = []
    for i in range(FRAME_COUNT):
        angle = 360 * i / FRAME_COUNT
        frames.append([group([ARROW]),
                        group([P(ring_path(RX, RY, RR, 2.4), rule="evenodd")],
                             [arc(RX, RY, 3.7, angle, 1.4)])])
    return shape(frames[0], ARROW_HOT, frames)


def pointing_hand():
    return shape([group([
        R(12.6, 3.6, 3.4, 12, 1.7), R(15.4, 9.6, 3.1, 7, 1.55), R(18, 10.6, 3, 6.6, 1.5),
        R(20.5, 11.8, 2.8, 5.8, 1.4), R(12.6, 13.4, 10.7, 8.6, 3.4),
        R(9.4, 12.4, 3, 7.2, 1.5, tr="rotate(-32 10.9 16)"),
    ])], (14.3, 4))


def open_hand():
    return shape([group([
        R(10.2, 7.2, 2.8, 10, 1.4), R(13.1, 5.2, 2.8, 12, 1.4), R(16, 5.6, 2.8, 12, 1.4),
        R(18.9, 7.8, 2.8, 10, 1.4), R(10.2, 13, 11.5, 10.5, 4),
        R(6.6, 12.6, 3, 7.4, 1.5, tr="rotate(-38 8.1 16.3)"),
    ])], (16, 15))


def closed_hand():
    return shape([group([
        R(10.2, 10.8, 2.8, 5, 1.4), R(13.1, 10, 2.8, 5, 1.4), R(16, 10.2, 2.8, 5, 1.4),
        R(18.9, 11, 2.8, 5, 1.4), R(10.2, 12.6, 11.5, 10, 4),
        R(7.6, 14.2, 3, 6, 1.5, tr="rotate(-60 9.1 17.2)"),
    ])], (16, 16))


def text_beam():
    return shape([group([R(12, 7, 8, 1.8, 0.9), R(12, 23.2, 8, 1.8, 0.9), R(15.1, 7.8, 1.8, 16.4, 0.6)])],
                 (16, 16))


def resize(angle, h=9.5):
    return shape([group([P(double_arrow(h), tr=f"translate(16 16) rotate({angle})")])], (16, 16))


def four_way():
    d = double_arrow(10.5, head=4.4, spread=4.2, body=1.4)
    return shape([group([P(d, tr="translate(16 16)"), P(d, tr="translate(16 16) rotate(90)")])], (16, 16))


def split():
    """col-resize: a vertical bar with arrows to both sides; row-resize is it rotated."""
    return shape([group([R(15.1, 6, 1.8, 20, 0.6),
                        P(single_arrow(6.6, 4.2, 4, 1.4), tr="translate(5 16)"),
                        P(single_arrow(6.6, 4.2, 4, 1.4), tr="translate(27 16) rotate(180)")])], (16, 16))


def to_side():
    """top_side: an arrow to the bar above; the other sides are it rotated."""
    return shape([group([R(8.5, 4.2, 15, 1.8, 0.6), P(single_arrow(13.6), tr="translate(16 9.4) rotate(90)")])],
                 (16, 5.1))


def to_corner():
    """top_left_corner: corner bars and a diagonal arrow into the corner; the other corners are it rotated."""
    return shape([group([R(5, 5, 12, 1.8, 0.6), R(5, 5, 1.8, 12, 0.6),
                        P(single_arrow(12), tr="translate(11.2 11.2) rotate(45)")])], (5.9, 5.9))


def direction_arrow():
    """up-arrow: a single upward arrow; the other directions are it rotated."""
    return shape([group([P(single_arrow(20, 5.6, 5.4, 1.6), tr="translate(16 5) rotate(90)")])], (16, 5))


def plus_sign():
    return shape([group([R(14.6, 7, 2.8, 18, 0.6), R(7, 14.6, 18, 2.8, 0.6)])], (16, 16))


def crosshair():
    return shape([group([R(15.3, 5.3, 1.4, 21.4, 0.4), R(5.3, 15.3, 21.4, 1.4, 0.4)])], (16, 16))


def x_mark():
    return shape([group([R(14.6, 6.5, 2.8, 19, 0.6, tr="rotate(45 16 16)"),
                        R(14.6, 6.5, 2.8, 19, 0.6, tr="rotate(-45 16 16)")])], (16, 16))


def not_allowed():
    d = ("M16 7.5a8.5 8.5 0 1 1 0 17a8.5 8.5 0 1 1 0-17z"
         "M16 10.7a5.3 5.3 0 0 0-4.1 8.6l7.4-7.4A5.3 5.3 0 0 0 16 10.7z"
         "M20.1 12.8l-7.4 7.4a5.3 5.3 0 0 0 7.4-7.4z")
    return shape([group([P(d, rule="evenodd")])], (16, 16))


def magnifier(plus):
    accent = [filled('<rect x="10.8" y="13.2" width="6.4" height="1.6" rx=".5"/>')]
    if plus:
        accent.append(filled('<rect x="13.2" y="10.8" width="1.6" height="6.4" rx=".5"/>'))
    return shape([group([C(14, 14, 6.6), R(-1.6, 6, 3.2, 8, 1.6, tr="translate(14 14) rotate(-45)")], accent)],
                 (14, 14))


def pencil():
    tr = "translate(4.5 27.5) rotate(-45)"
    return shape([group([P("M0 0L5.5 -2.7L5.5 2.7Z", round_=0.6, tr=tr), R(5.5, -2.7, 15, 5.4, 1, tr=tr)],
                       [f'<path d="M5.5 -2.7V2.7" stroke="{OUTLINE}" stroke-width="1" transform="{tr}"/>',
                        filled(f'<path d="M0 0L2 -1L2 1Z" transform="{tr}"/>')])], (4.5, 27.5))


def dropper():
    tr = "translate(4.5 27.5) rotate(-45)"
    return shape([group([P("M0 0L3 -1.3L11 -1.3L11 1.3L3 1.3Z", round_=0.5, tr=tr),
                        R(11, -2.8, 2.2, 5.6, 0.6, tr=tr), R(13.2, -2.3, 7.5, 4.6, 2.3, tr=tr)])],
                 (4.5, 27.5))


def mirrored_arrow():
    return shape([group([ARROW], tr="translate(32 0) scale(-1 1)")], (32 - ARROW_HOT[0], ARROW_HOT[1]))


def center_arrow():
    """center_ptr: an arrow pointing up."""
    return shape([group([ARROW], tr="translate(10.8 0) rotate(22.5 5.2 4)")], (16, 4))


def shapes():
    return {
        "default": shape([group([ARROW])], ARROW_HOT),
        "help": badged(QUESTION),
        "alias": badged(LINK),
        "copy": badged(PLUS),
        "context-menu": badged(MENU, badge=R(RX - 4.8, RY - 4.8, 9.6, 9.6, 2.2)),
        "no-drop": badged(NO_SMALL),
        "progress": progress(),
        "wait": wait_ring(),
        "pointer": pointing_hand(),
        "openhand": open_hand(),
        "dnd-move": closed_hand(),
        "text": text_beam(),
        "vertical-text": rotated(text_beam(), 90),
        "size_hor": resize(0),
        "size_ver": resize(90),
        "size_fdiag": resize(45, 8.2),
        "size_bdiag": resize(-45, 8.2),
        "fleur": four_way(),
        "col-resize": split(),
        "row-resize": rotated(split(), 90),
        "top_side": to_side(),
        "right_side": rotated(to_side(), 90),
        "bottom_side": rotated(to_side(), 180),
        "left_side": rotated(to_side(), 270),
        "top_left_corner": to_corner(),
        "top_right_corner": rotated(to_corner(), 90),
        "bottom_right_corner": rotated(to_corner(), 180),
        "bottom_left_corner": rotated(to_corner(), 270),
        "up-arrow": direction_arrow(),
        "right-arrow": rotated(direction_arrow(), 90),
        "down-arrow": rotated(direction_arrow(), 180),
        "left-arrow": rotated(direction_arrow(), 270),
        "cell": plus_sign(),
        "crosshair": crosshair(),
        "x-cursor": x_mark(),
        "not-allowed": not_allowed(),
        "zoom-in": magnifier(True),
        "zoom-out": magnifier(False),
        "pencil": pencil(),
        "color-picker": dropper(),
        "right_ptr": mirrored_arrow(),
        "center_ptr": center_arrow(),
    }


# Aliases: name -> the name of the drawn shape. Covers every name in common themes (Breeze,
# Adwaita, capitaine, Bibata) and the CSS / Wayland cursor-shape names; a test checks this.
ALIASES = {
    # arrow
    "left_ptr": "default", "arrow": "default", "top_left_arrow": "default",
    "wayland-cursor": "default",
    "size-hor": "size_hor", "size-ver": "size_ver", "size-fdiag": "size_fdiag", "size-bdiag": "size_bdiag",
    # arrows with a badge
    "question_arrow": "help", "left_ptr_help": "help", "whats_this": "help", "dnd-ask": "help",
    "5c6cd98b3f3ebcb1f9c7f1c204630408": "help", "d9ce0ab605698f320427677b458ad60b": "help",
    "link": "alias", "dnd-link": "alias", "3085a0e285430894940527032f8b26df": "alias",
    "640fb0e74195791501fd1ed57b41487f": "alias", "a2a266d0498c3104214a47bd64ab0fc8": "alias",
    "dnd-copy": "copy", "1081e37283d90000800003c07f3ef6bf": "copy",
    "6407b0e94181790501fd1e167b474872": "copy", "b66166c04f8c3109214a4fbd64a50fc8": "copy",
    "forbidden": "no-drop", "dnd-no-drop": "no-drop", "dnd_no_drop": "no-drop", "dnd-none": "dnd-move",
    "left_ptr_watch": "progress", "half-busy": "progress", "00000000000000020006000e7e9ffc3f": "progress",
    "08e8e1c95fe2fc01f976f1e063a24ccd": "progress", "3ecb610c1bf2410f44200f48c40d3599": "progress",
    "watch": "wait",
    # hands
    "hand1": "pointer", "hand2": "pointer", "pointing_hand": "pointer",
    "9d800788f1b08800ae810202380a0822": "pointer", "e29285e634086352946a0e7090d73106": "pointer",
    "grab": "openhand",
    "closedhand": "dnd-move", "grabbing": "dnd-move", "move": "dnd-move", "pointer-move": "dnd-move",
    "4498f0e0c1937ffe01fd06f973665830": "dnd-move", "9081237383d90e509aa00f00170e968f": "dnd-move",
    "fcf21c00b30f7e3f83fe0dfd12e71cff": "dnd-move",
    # text
    "ibeam": "text", "xterm": "text",
    # resizing
    "ew-resize": "size_hor", "e-resize": "size_hor", "w-resize": "size_hor", "h_double_arrow": "size_hor",
    "sb_h_double_arrow": "size_hor", "028006030e0e7ebffc7f7070c0600140": "size_hor",
    "ns-resize": "size_ver", "n-resize": "size_ver", "s-resize": "size_ver", "v_double_arrow": "size_ver",
    "sb_v_double_arrow": "size_ver", "double_arrow": "size_ver", "00008160000006810000408080010102": "size_ver",
    "2870a09082c103050810ffdffffe0204": "size_ver",
    "nwse-resize": "size_fdiag", "nw-resize": "size_fdiag", "se-resize": "size_fdiag",
    "bd_double_arrow": "size_fdiag", "c7088f0f3e6c8088236ef8e1e3e70000": "size_fdiag",
    "nesw-resize": "size_bdiag", "ne-resize": "size_bdiag", "sw-resize": "size_bdiag",
    "fd_double_arrow": "size_bdiag", "fcf1c3c7cd4491d801f1e1c78f100000": "size_bdiag",
    "size_all": "fleur", "all-scroll": "fleur", "all-resize": "fleur",
    "split_h": "col-resize", "14fef782d02440884392942c11205230": "col-resize",
    "split_v": "row-resize",
    "top_tee": "top_side", "bottom_tee": "bottom_side", "left_tee": "left_side", "right_tee": "right_side",
    "ul_angle": "top_left_corner", "ur_angle": "top_right_corner",
    "ll_angle": "bottom_left_corner", "lr_angle": "bottom_right_corner",
    "sb_up_arrow": "up-arrow", "sb_down_arrow": "down-arrow",
    "sb_left_arrow": "left-arrow", "sb_right_arrow": "right-arrow",
    # marks
    "plus": "cell",
    "cross": "crosshair", "tcross": "crosshair", "cross_reverse": "crosshair", "diamond_cross": "crosshair",
    "dotbox": "crosshair", "dot_box_mask": "crosshair", "draped_box": "crosshair", "target": "crosshair",
    "icon": "crosshair",
    "X_cursor": "x-cursor", "pirate": "x-cursor",
    "circle": "not-allowed", "crossed_circle": "not-allowed", "03b6e0fcb3499374a867c041f52298f0": "not-allowed",
    "draft": "pencil", "draft_large": "right_ptr", "draft_small": "right_ptr",
}


# ---------------------------------------------------------------- SVG

def _layer(parts, fill, outline_color, extra_width, tr):
    """Draws the parts in one color, each with its own rounding."""
    content = []
    for xml, round_ in parts:
        k = 2 * extra_width + round_
        content.append(xml.replace("/>", f' stroke-width="{round(k, 3)}"/>', 1))
    t = f' transform="{tr}"' if tr else ""
    return (f'<g fill="{fill}" stroke="{outline_color}" stroke-linejoin="round"{t}>'
            + "".join(content) + "</g>")


def svg(groups):
    g = SHADOW
    shadow = "".join(_layer(grp["parts"], "#000", "#000", OUTLINE_WIDTH, grp["tr"]) for grp in groups)
    body = ""
    for grp in groups:
        body += _layer(grp["parts"], OUTLINE, OUTLINE, OUTLINE_WIDTH, grp["tr"])
        body += _layer(grp["parts"], FILL, FILL, 0, grp["tr"])
        if grp["accent"]:
            t = f' transform="{grp["tr"]}"' if grp["tr"] else ""
            body += f"<g{t}>" + "".join(grp["accent"]) + "</g>"
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{CANVAS}" height="{CANVAS}" '
            f'viewBox="0 0 {CANVAS} {CANVAS}">'
            f'<filter id="shadow" x="-50%" y="-50%" width="200%" height="200%" '
            f'color-interpolation-filters="sRGB"><feGaussianBlur stdDeviation="{g["blur"]}"/></filter>'
            f'<g filter="url(#shadow)" opacity="{g["opacity"]}" transform="translate(0 {g["offset"]})">{shadow}</g>'
            f"{body}</svg>\n")


# ---------------------------------------------------------------- generation

def svg_theme(target):
    """Writes cursors_scalable/<shape>/ (SVG + metadata.json)."""
    root = pathlib.Path(target) / "cursors_scalable"
    for name, s in shapes().items():
        d = root / name
        d.mkdir(parents=True)
        frames = s["frames"] or [s["groups"]]
        meta = []
        for i, grp in enumerate(frames):
            filename = f"{name}.svg" if len(frames) == 1 else f"{name}-{i + 1:02d}.svg"
            (d / filename).write_text(svg(grp))
            m = {"filename": filename, "hotspot_x": s["hotspot"][0], "hotspot_y": s["hotspot"][1],
                 "nominal_size": NOMINAL}
            if len(frames) > 1:
                m["delay"] = FRAME_MS
            meta.append(m)
        (d / "metadata.json").write_text(json.dumps(meta, indent=4) + "\n")


def link_aliases(folder):
    for name, target in sorted(ALIASES.items()):
        os.symlink(target, pathlib.Path(folder) / name)


# ---------------------------------------------------------------- bitmap (Xcursor)
#
# The SVG is drawn with the Qt renderer KWin also uses (QSvgRenderer); the file format is
# libXcursor's: header, table of contents, and a premultiplied ARGB image for each frame.

XCUR_IMAGE = 0xFFFD0002


def _qt():
    os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
    from PySide6.QtGui import QGuiApplication
    return QGuiApplication.instance() or QGuiApplication([])


def render(svg_path, px):
    """Draws the SVG into px×px premultiplied ARGB bytes (BGRA in memory)."""
    from PySide6.QtCore import Qt
    from PySide6.QtGui import QImage, QPainter
    from PySide6.QtSvg import QSvgRenderer
    _qt()
    r = QSvgRenderer(str(svg_path))
    if not r.isValid():
        raise SystemExit(f"generate: cannot read SVG: {svg_path}")
    img = QImage(px, px, QImage.Format.Format_ARGB32_Premultiplied)
    img.fill(Qt.GlobalColor.transparent)
    p = QPainter(img)
    p.setRenderHint(QPainter.RenderHint.Antialiasing)
    r.render(p)
    p.end()
    assert img.bytesPerLine() == px * 4
    return bytes(img.constBits())


def xcursor_write(path, images):
    """images: a list of (nominal, pixels, hot_x, hot_y, delay, bytes)."""
    n = len(images)
    offset_ = 16 + 12 * n
    headers, body = [], b""
    for nom, px, hx, hy, delay, data in images:
        headers.append(struct.pack("<III", XCUR_IMAGE, nom, offset_ + len(body)))
        body += struct.pack("<IIIIIIIII", 36, XCUR_IMAGE, nom, 1, px, px, hx, hy, delay) + data
    pathlib.Path(path).write_bytes(struct.pack("<4sIII", b"Xcur", 16, 0x10000, n) + b"".join(headers) + body)


def xcursor_read(path):
    """Decodes an Xcursor file into a list of (nominal, width, height, hot_x, hot_y, delay, bytes)."""
    b = pathlib.Path(path).read_bytes()
    if b[:4] != b"Xcur":
        raise ValueError(f"not an Xcursor file: {path}")
    n = struct.unpack("<I", b[12:16])[0]
    result = []
    for i in range(n):
        kind, _, offset_ = struct.unpack("<III", b[16 + i * 12:28 + i * 12])
        if kind != XCUR_IMAGE:
            continue
        _, _, nom, _, w, h_, hx, hy, delay = struct.unpack("<IIIIIIIII", b[offset_:offset_ + 36])
        result.append((nom, w, h_, hx, hy, delay, b[offset_ + 36:offset_ + 36 + w * h_ * 4]))
    return result


def bitmap_theme(target):
    """Turns every shape in cursors_scalable into an Xcursor file at the SCALES sizes."""
    source = pathlib.Path(target) / "cursors_scalable"
    out = pathlib.Path(target) / "cursors"
    out.mkdir()
    for d in sorted(source.iterdir()):
        meta = json.loads((d / "metadata.json").read_text())
        images = []
        for scale in SCALES:
            px = round(CANVAS * NOMINAL * scale / meta[0]["nominal_size"])
            for m in meta:
                k = px / CANVAS
                images.append((round(NOMINAL * scale), px, round(m["hotspot_x"] * k),
                                   round(m["hotspot_y"] * k), m.get("delay", 0), render(d / m["filename"], px)))
        xcursor_write(out / d.name, images)


def generate(target):
    target = pathlib.Path(target)
    if target.exists() and any(target.iterdir()):
        raise SystemExit(f"generate: target is not empty: {target}")
    target.mkdir(parents=True, exist_ok=True)
    svg_theme(target)
    bitmap_theme(target)
    link_aliases(target / "cursors_scalable")
    link_aliases(target / "cursors")
    (target / "index.theme").write_text(
        f"[Icon Theme]\nName={NAME}\nName[tr]={NAME_TR}\n"
        "Comment=Cursors with a light fill and a dark outline\n"
        "Comment[tr]=Açık dolgulu, koyu kenarlı imleçler\n"
        "Inherits=breeze_cursors\n")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    generate(sys.argv[1])
