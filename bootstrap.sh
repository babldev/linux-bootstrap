#!/usr/bin/env bash
# Set up a new machine: run every step in this repo. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

./packages/install.sh
./git-config/install.sh
./vscode/install.sh
./chrome/install.sh
./mac-like-linux-keyboard/install.sh
./gnome-settings/install.sh

echo "Bootstrap done."
