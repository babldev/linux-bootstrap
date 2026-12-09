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

# 12-hour clock (top bar, plus GTK file pickers)
gsettings set org.gnome.desktop.interface clock-format '12h'
gsettings set org.gtk.Settings.FileChooser clock-format '12h'
gsettings set org.gtk.gtk4.Settings.FileChooser clock-format '12h'

# Touchpad (Settings > Mouse & Touchpad): two-finger click for right click rather than
# the bottom-right corner, and press to click (tap to click off)
gsettings set org.gnome.desktop.peripherals.touchpad click-method 'fingers'
gsettings set org.gnome.desktop.peripherals.touchpad tap-to-click false

# Battery percentage in the top bar
gsettings set org.gnome.desktop.interface show-battery-percentage true

# Ubuntu Dock: on the right, auto-hides (same as Settings > Ubuntu Desktop > Dock)
DOCK=org.gnome.shell.extensions.dash-to-dock
gsettings set $DOCK dock-position 'RIGHT'
gsettings set $DOCK dock-fixed false
gsettings set $DOCK autohide true
gsettings set $DOCK dash-max-icon-size 38  # smaller icons (default 48)

# Desktop icons (Ubuntu's Desktop Icons NG): kept arranged from the top-right corner,
# like a Mac. Drives and volumes shown, sorted first so they sit at the top.
DING=org.gnome.shell.extensions.ding
gsettings set $DING start-corner 'top-right'
gsettings set $DING keep-arranged true
gsettings set $DING arrangeorder 'MODIFIEDTIME'
gsettings set $DING sort-special-folders true
gsettings set $DING show-volumes true
gsettings set $DING add-volumes-opposite false

# Enhanced Tiling off (Settings > Ubuntu Desktop)
gnome-extensions disable tiling-assistant@ubuntu.com

# No snapping when dragging windows to screen edges; keyboard tiling still works
# (Super+Left/Right = half screen, Super+Up/Down = maximize/restore)
gsettings set org.gnome.mutter edge-tiling false

# One desktop, no extra workspaces (Settings > Multitasking > Fixed number of workspaces: 1)
gsettings set org.gnome.mutter dynamic-workspaces false
gsettings set org.gnome.desktop.wm.preferences num-workspaces 1

# Screenshot UI: Print, plus Alt+Shift+S. The MX Keys S screenshot key sends Win+Shift+S,
# which the mac-like-linux-keyboard remap turns into Alt+Shift+S.
gsettings set org.gnome.shell.keybindings show-screenshot-ui "['Print', '<Shift><Alt>s']"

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
