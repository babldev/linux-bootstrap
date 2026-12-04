#!/usr/bin/env bash
# apt packages I use on every machine. Installs only what's missing.
set -euo pipefail

PACKAGES=(
  neovim
  cmake
  curl
  minicom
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
