#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/Retro95-Dark"
ICON_SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/Retro95-Dark/icons/Retro95-Dark"
DEST_DIR="${HOME}/.themes/Retro95-Dark"
ICON_DEST_DIR="${HOME}/.icons/Retro95-Dark"
FONT_DIR="${HOME}/.local/share/fonts"

case "${1-}" in
  "" )
    ;;
  --system )
    DEST_DIR="/usr/share/themes/Retro95-Dark"
    ICON_DEST_DIR="/usr/share/icons/Retro95-Dark"
    FONT_DIR="/usr/share/fonts/truetype"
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

FIXEDSYS_URL="https://github.com/kika/fixedsys/releases/download/v3.02.8/FSEX302.ttf"
FIXEDSYS_FILE="FSEX302.ttf"

case "$FONT_DIR" in
  /usr/share/fonts/truetype )
    sudo mkdir -p "$FONT_DIR"
    if ! fc-list | grep -q "Fixedsys Excelsior"; then
      echo "Installing Fixedsys Excelsior..."
      sudo wget -q -O "$FONT_DIR/$FIXEDSYS_FILE" "$FIXEDSYS_URL"
      sudo fc-cache -f
      echo "installed: $FONT_DIR/$FIXEDSYS_FILE"
    else
      echo "Fixedsys Excelsior already installed"
    fi
    ;;
  * )
    mkdir -p "$FONT_DIR"
    if ! fc-list | grep -q "Fixedsys Excelsior"; then
      echo "Installing Fixedsys Excelsior..."
      wget -q -O "$FONT_DIR/$FIXEDSYS_FILE" "$FIXEDSYS_URL"
      fc-cache -f
      echo "installed: $FONT_DIR/$FIXEDSYS_FILE"
    else
      echo "Fixedsys Excelsior already installed"
    fi
    ;;
esac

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
xfconf-query -c xsettings -p /Gtk/FontName -t string -s "Fixedsys Excelsior 10" --create 2>/dev/null || true

PANEL_COUNT=$(xfconf-query -c xfce4-panel -p /panels 2>/dev/null | grep -o '[0-9]*' | head -1 || echo "1")
for i in $(seq 0 $((PANEL_COUNT - 1))); do
  xfconf-query -c xfce4-panel -p "/panels/panel-$i/font-name" -t string -s "Fixedsys Excelsior 10" --create 2>/dev/null || true
done


