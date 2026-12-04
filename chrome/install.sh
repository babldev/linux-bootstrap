#!/usr/bin/env bash
# Google Chrome from Google's .deb, per https://support.google.com/chrome/answer/95346
# The package adds Google's apt repo and signing key itself, so updates come through apt.
# Safe to re-run.
set -euo pipefail

if dpkg -s google-chrome-stable >/dev/null 2>&1; then
  echo "Google Chrome already installed."
  exit 0
fi

ARCH=$(dpkg --print-architecture)   # amd64 (arm64 .deb also offered by Google)
URL="https://dl.google.com/linux/direct/google-chrome-stable_current_${ARCH}.deb"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fL --proto '=https' -o "$TMP/google-chrome.deb" "$URL"
chmod 755 "$TMP"   # apt's _apt user must be able to read the local .deb
sudo apt-get install -y "$TMP/google-chrome.deb"
