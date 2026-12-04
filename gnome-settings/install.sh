#!/usr/bin/env bash
# GNOME desktop preferences. Safe to re-run.
set -euo pipefail

# Ptyxis terminal: no audible or visual bell (also silences bash tab-completion beeps)
gsettings set org.gnome.Ptyxis audible-bell false
gsettings set org.gnome.Ptyxis visual-bell false

# Fonts (same as GNOME Tweaks > Fonts): Noto Sans for interface/documents, Noto Sans Mono for monospace
if ! dpkg -s fonts-noto-core fonts-noto-mono >/dev/null 2>&1; then
  sudo apt-get install -y fonts-noto-core fonts-noto-mono
fi
gsettings set org.gnome.desktop.interface font-name 'Noto Sans 11'
gsettings set org.gnome.desktop.interface document-font-name 'Noto Sans 11'
gsettings set org.gnome.desktop.interface monospace-font-name 'Noto Sans Mono 11'
gsettings set org.gnome.desktop.wm.preferences titlebar-font 'Noto Sans Bold 11'

# Battery percentage in the top bar
gsettings set org.gnome.desktop.interface show-battery-percentage true

# Ubuntu Dock: on the right, auto-hides (same as Settings > Ubuntu Desktop > Dock)
DOCK=org.gnome.shell.extensions.dash-to-dock
gsettings set $DOCK dock-position 'RIGHT'
gsettings set $DOCK dock-fixed false
gsettings set $DOCK autohide true

# Enhanced Tiling off (Settings > Ubuntu Desktop)
gnome-extensions disable tiling-assistant@ubuntu.com

# No snapping when dragging windows to screen edges; keyboard tiling still works
# (Super+Left/Right = half screen, Super+Up/Down = maximize/restore)
gsettings set org.gnome.mutter edge-tiling false

# Files (Nautilus): list view instead of the icon grid
gsettings set org.gnome.nautilus.preferences default-folder-viewer 'list-view'

# Pinned dock apps. Replaces Ubuntu's defaults (Firefox, Thunderbird, LibreOffice, ...).
# Runs after the app steps, so these launchers exist on a fresh machine.
gsettings set org.gnome.shell favorite-apps "[
  'org.gnome.Nautilus.desktop',
  'snap-store_snap-store.desktop',
  'google-chrome.desktop',
  'com.microsoft.VSCode.desktop',
  'com.anthropic.Claude.desktop',
  'slack_slack.desktop',
  'org.gnome.Ptyxis.desktop'
]"

echo "GNOME settings applied."
