#!/usr/bin/env bash
# Mac-like modifiers on Linux (GNOME): Ctrl beside the space bar, Ctrl+Tab switches apps.
# Usage: ./install.sh          install
#        ./install.sh --undo   remove
set -euo pipefail

HWDB_NAME=90-mac-like-modifiers.hwdb
HWDB_DST=/etc/udev/hwdb.d/$HWDB_NAME
HERE=$(cd "$(dirname "$0")" && pwd)
WM=org.gnome.desktop.wm.keybindings

reload_hwdb() {
  sudo systemd-hwdb update
  sudo udevadm trigger --subsystem-match=input --action=change
}

if [[ "${1:-}" == "--undo" ]]; then
  sudo rm -f "$HWDB_DST"
  reload_hwdb
  gsettings reset $WM switch-applications
  gsettings reset $WM switch-applications-backward
  gsettings reset $WM switch-group
  echo "Removed. Reconnect Bluetooth keyboards if they still use the old mapping."
  exit 0
fi

sudo install -m 644 "$HERE/$HWDB_NAME" "$HWDB_DST"
reload_hwdb

gsettings set $WM switch-applications "['<Control>Tab', '<Super>Tab']"
gsettings set $WM switch-applications-backward "['<Shift><Control>Tab', '<Shift><Super>Tab']"
gsettings set $WM switch-group "['<Control>Above_Tab', '<Super>Above_Tab', '<Alt>Above_Tab']"

echo "Done. Thumb+C/V should copy/paste; corner key opens Activities."
echo "Reconnect Bluetooth keyboards if they don't pick it up."
