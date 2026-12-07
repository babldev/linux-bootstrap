#!/usr/bin/env bash
# Turn off mouse back/forward side buttons (see the .hwdb for which mice).
# Usage: ./install.sh          install
#        ./install.sh --undo   remove
set -euo pipefail

HWDB_NAME=91-no-mouse-side-buttons.hwdb
HWDB_DST=/etc/udev/hwdb.d/$HWDB_NAME
HERE=$(cd "$(dirname "$0")" && pwd)

reload_hwdb() {
  sudo systemd-hwdb update
  sudo udevadm trigger --subsystem-match=input --action=change
}

if [[ "${1:-}" == "--undo" ]]; then
  sudo rm -f "$HWDB_DST"
  reload_hwdb
  echo "Removed. Side buttons work again (replug the mouse if not)."
  exit 0
fi

sudo install -m 644 "$HERE/$HWDB_NAME" "$HWDB_DST"
reload_hwdb
echo "Done. Back/forward side buttons are off on the listed mice."
