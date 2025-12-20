#!/usr/bin/env bash
set -euo pipefail

DEST_DIR="${HOME}/.themes/Retro95-Dark"
ICON_DEST_DIR="${HOME}/.icons/Retro95-Dark"
FONT_DIR="${HOME}/.local/share/fonts"
FIXEDSYS_FILE="Fixedsys Excelsior.ttf"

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

xfconf-query -c xsettings -p /Net/ThemeName -t string -s Adwaita-dark --create 2>/dev/null || true
xfconf-query -c xsettings -p /Net/IconThemeName -t string -s Mint-Y-Sand --create 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/theme -t string -s Default --create 2>/dev/null || true

CURRENT_FONT=$(xfconf-query -c xsettings -p /Gtk/FontName 2>/dev/null || echo "")
if echo "$CURRENT_FONT" | grep -qi "fixedsys"; then
  xfconf-query -c xsettings -p /Gtk/FontName -t string -s "Sans 10" --create 2>/dev/null || true
  echo "Restored default font"
fi

PANEL_COUNT=$(xfconf-query -c xfce4-panel -p /panels 2>/dev/null | grep -o '[0-9]*' | head -1 || echo "1")
for i in $(seq 0 $((PANEL_COUNT - 1))); do
  PANEL_FONT=$(xfconf-query -c xfce4-panel -p "/panels/panel-$i/font-name" 2>/dev/null || echo "")
  if echo "$PANEL_FONT" | grep -qi "fixedsys"; then
    xfconf-query -c xfce4-panel -p "/panels/panel-$i/font-name" -t string -s "Sans 10" --create 2>/dev/null || true
  fi
done

case "$DEST_DIR" in
  /usr/share/themes/Retro95-Dark )
    sudo rm -rf -- "$DEST_DIR"
    sudo rm -rf -- "$ICON_DEST_DIR"
    if [ -f "$FONT_DIR/$FIXEDSYS_FILE" ]; then
      sudo rm -f -- "$FONT_DIR/$FIXEDSYS_FILE"
      sudo fc-cache -f
      echo "removed: $FONT_DIR/$FIXEDSYS_FILE"
    fi
    ;;
  * )
    rm -rf -- "$DEST_DIR"
    rm -rf -- "$ICON_DEST_DIR"
    if [ -f "$FONT_DIR/$FIXEDSYS_FILE" ]; then
      rm -f -- "$FONT_DIR/$FIXEDSYS_FILE"
      fc-cache -f
      echo "removed: $FONT_DIR/$FIXEDSYS_FILE"
    fi
    ;;
esac

echo "removed: $DEST_DIR"
echo "removed: $ICON_DEST_DIR"


