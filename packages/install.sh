#!/usr/bin/env bash
# apt packages I use on every machine. Installs only what's missing.
set -euo pipefail

PACKAGES=(
  neovim
  cmake
  build-essential   # gcc, g++, make for cmake builds
  python3-venv      # python3 -m venv (Ubuntu leaves it out)
  curl
  tio
  git
  wl-clipboard
)

missing=()
for p in "${PACKAGES[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p")
done

if ((${#missing[@]})); then
  sudo apt-get update
  sudo apt-get install -y "${missing[@]}"
else
  echo "All packages already installed."
fi

# Serial ports (/dev/ttyUSB*, /dev/ttyACM*) belong to the dialout group; join it so tio works without sudo.
if id -nG "$USER" | tr ' ' '\n' | grep -qx dialout; then
  echo "$USER already in dialout."
else
  sudo usermod -aG dialout "$USER"
  echo "Added $USER to dialout. Log out and back in for serial access."
fi
