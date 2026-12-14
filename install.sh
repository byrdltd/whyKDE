#!/usr/bin/env bash
# Installs whyKDE for the current user. Usage: ./install.sh [corner|pulse|soft-cursor|all]...
#   corner, pulse   Plasma applets: installed (or updated) with kpackagetool6, translations included
#   soft-cursor     cursor theme: generated into ~/.icons/byrdltd-soft-cursor (needs python-pyside6)
# Without arguments everything is installed. Nothing is applied: add the applets to a panel and pick
# the cursor theme in System Settings yourself. Plasma must restart to load a new applet version.
set -euo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() { echo "install: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null || fail "$1 is missing ($2)"; }

install_applet() {
    local name=$1 dir=$ROOT/plasma/applets/$1 copy=$TMP/$1 id po lang
    [ -f "$dir/package/metadata.json" ] || fail "unknown applet: $name"
    need kpackagetool6 "part of Plasma"
    need msgfmt "the gettext package"
    # Shared components are links in the source tree; the installed package holds real files
    cp -rL "$dir/package" "$copy"
    id=$(sed -n 's/.*"Id": *"\([^"]*\)".*/\1/p' "$copy/metadata.json")
    for po in "$dir"/po/*.po; do
        [ -e "$po" ] || continue
        lang=$(basename "$po" .po)
        mkdir -p "$copy/contents/locale/$lang/LC_MESSAGES"
        msgfmt --check -o "$copy/contents/locale/$lang/LC_MESSAGES/plasma_applet_$id.mo" "$po"
    done
    if kpackagetool6 -t Plasma/Applet -s "$id" >/dev/null 2>&1; then
        kpackagetool6 -t Plasma/Applet -u "$copy" >/dev/null
    else
        kpackagetool6 -t Plasma/Applet -i "$copy" >/dev/null
    fi
    echo "· $id installed"
}

install_cursor() {
    local id target
    need python3 "Python 3"
    python3 -c 'import PySide6' 2>/dev/null || fail "PySide6 is missing (the python-pyside6 package)"
    id=$(cd "$ROOT/plasma/themes/soft-cursor" && python3 -I -B -c 'import sys; sys.path.insert(0, "."); import generate; print(generate.ID)')
    # KDE's cursor list looks in ~/.icons and /usr/share/icons, not in ~/.local/share/icons
    target=$HOME/.icons/$id
    QT_QPA_PLATFORM=offscreen python3 -I -B "$ROOT/plasma/themes/soft-cursor/generate.py" "$TMP/cursor"
    mkdir -p "$HOME/.icons"
    rm -rf "$target.new"; cp -a "$TMP/cursor" "$target.new"
    rm -rf "$target"; mv "$target.new" "$target"
    echo "· $id installed in $target"
}

[ $# -gt 0 ] || set -- all
for part in "$@"; do
    case $part in
        corner|pulse) install_applet "$part";;
        soft-cursor) install_cursor;;
        all) install_applet corner; install_applet pulse; install_cursor;;
        *) fail "unknown part: $part (corner, pulse, soft-cursor or all)";;
    esac
done
