#!/usr/bin/env bash
set -euo pipefail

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

xfconf-query -c xsettings -p /Net/ThemeName -t string -s Adwaita-dark --create 2>/dev/null || true
xfconf-query -c xsettings -p /Net/IconThemeName -t string -s Mint-Y-Sand --create 2>/dev/null || true
xfconf-query -c xfwm4 -p /general/theme -t string -s Default --create 2>/dev/null || true

case "$DEST_DIR" in
  /usr/share/themes/Retro95-Dark )
    sudo rm -rf -- "$DEST_DIR"
    sudo rm -rf -- "$ICON_DEST_DIR"
    ;;
  * )
    rm -rf -- "$DEST_DIR"
    rm -rf -- "$ICON_DEST_DIR"
    ;;
esac

echo "removed: $DEST_DIR"
echo "removed: $ICON_DEST_DIR"


