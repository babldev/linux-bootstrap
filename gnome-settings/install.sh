#!/usr/bin/env bash
# GNOME desktop preferences. Safe to re-run.
set -euo pipefail

# Ptyxis terminal: no audible or visual bell (also silences bash tab-completion beeps)
gsettings set org.gnome.Ptyxis audible-bell false
gsettings set org.gnome.Ptyxis visual-bell false

echo "GNOME settings applied."
