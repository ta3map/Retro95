#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/Retro95-Dark"
ICON_SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/Retro95-Dark/icons/Retro95-Dark"
DEST_DIR="${HOME}/.themes/Retro95-Dark"
ICON_DEST_DIR="${HOME}/.icons/Retro95-Dark"

case "${1-}" in
  "" )
    ;;
  --system )
    DEST_DIR="/usr/share/themes/Retro95-Dark"
    ICON_DEST_DIR="/usr/share/icons/Retro95-Dark"
    shift
    ;;
  * )
    echo "usage: $0 [--system]" >&2
    exit 2
    ;;
esac

mkdir -p "$(dirname -- "$DEST_DIR")"
rm -rf -- "$DEST_DIR"
mkdir -p "$(dirname -- "$ICON_DEST_DIR")"
rm -rf -- "$ICON_DEST_DIR"

case "$DEST_DIR" in
  /usr/share/themes/Retro95-Dark )
    sudo mkdir -p "/usr/share/themes"
    sudo mkdir -p "/usr/share/icons"
    sudo rm -rf -- "$DEST_DIR"
    sudo cp -a -- "$SRC_DIR" "$DEST_DIR"
    sudo rm -rf -- "$ICON_DEST_DIR"
    sudo cp -a -- "$ICON_SRC_DIR" "$ICON_DEST_DIR"
    ;;
  * )
    cp -a -- "$SRC_DIR" "$DEST_DIR"
    cp -a -- "$ICON_SRC_DIR" "$ICON_DEST_DIR"
    ;;
esac

echo "installed: $DEST_DIR"
echo "installed: $ICON_DEST_DIR"

CURRENT_THEME=$(xfconf-query -c xsettings -p /Net/ThemeName 2>/dev/null || echo "")
CURRENT_ICON_THEME=$(xfconf-query -c xsettings -p /Net/IconThemeName 2>/dev/null || echo "")

if [ "$CURRENT_THEME" = "Retro95-Dark" ]; then
  xfconf-query -c xsettings -p /Net/ThemeName -t string -s Adwaita 2>/dev/null || true
  xfconf-query -c xfwm4 -p /general/theme -t string -s Adwaita 2>/dev/null || true
  sleep 0.5
fi

xfconf-query -c xsettings -p /Net/ThemeName -t string -s Retro95-Dark --create 2>/dev/null || true
xfconf-query -c xsettings -p /Net/IconThemeName -t string -s Retro95-Dark --create 2>/dev/null || true
xfconf-query -c xsettings -p /Gtk/ApplicationPreferDarkTheme -t bool -s true --create 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/theme -t string -s Retro95-Dark --create 2>/dev/null || true


