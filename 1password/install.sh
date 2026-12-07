#!/usr/bin/env bash
# 1Password desktop app from 1Password's apt repo, per https://support.1password.com/install-linux/
# (Debian/Ubuntu manual steps: signing key, apt source, debsig-verify policy). Updates come via apt.
# After installing: in the browser extension's settings, turn on "Integrate with 1Password app".
# Safe to re-run.
set -euo pipefail

# Signing key fingerprint published on the install page
FINGERPRINT=3FEF9748469ADBE15DA7CA80AC2D62742012EA22
KEY_ID=AC2D62742012EA22
KEY_URL=https://downloads.1password.com/linux/keys/1password.asc
KEYRING=/usr/share/keyrings/1password-archive-keyring.gpg
# The 1password package writes and manages this deb822 file itself, so use the same
# name: a 1password.list (what the install page and the CLI docs write) duplicates it.
SOURCES=/etc/apt/sources.list.d/1password.sources
LEGACY_LIST=/etc/apt/sources.list.d/1password.list

if [[ -f "$SOURCES" && -f "$LEGACY_LIST" ]]; then
  echo "Removing duplicate $LEGACY_LIST ($SOURCES covers the same repo)."
  sudo rm -f "$LEGACY_LIST"
fi

if dpkg -s 1password >/dev/null 2>&1; then
  echo "1Password already installed (updates via apt upgrade)."
  exit 0
fi

if [[ "$(dpkg --print-architecture)" != amd64 ]]; then
  echo "1Password's apt repo is amd64 only; on $(dpkg --print-architecture) use the tarball from the install page. Skipping."
  exit 0
fi

sudo apt-get install -y curl gpg

# Download the key once and check its fingerprint before trusting it
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fsSL --proto '=https' -o "$TMP/1password.asc" "$KEY_URL"
fprs=$(gpg --show-keys --with-colons "$TMP/1password.asc" | awk -F: '$1=="fpr"{print $10}' | head -1)
if [[ "$fprs" != "$FINGERPRINT" ]]; then
  echo "Unexpected 1Password signing key fingerprint: $fprs (expected $FINGERPRINT). Not installing." >&2
  exit 1
fi

# 1. apt signing key
[[ -f "$KEYRING" ]] || sudo gpg --dearmor -o "$KEYRING" "$TMP/1password.asc"

# 2. apt source
sudo rm -f "$LEGACY_LIST"
if [[ ! -f "$SOURCES" ]]; then
  sudo tee "$SOURCES" >/dev/null <<EOF
Types: deb
URIs: https://downloads.1password.com/linux/debian/amd64
Suites: stable
Components: main
Architectures: amd64
Signed-By: $KEYRING
EOF
fi

# 3. debsig-verify policy and keyring
sudo mkdir -p "/etc/debsig/policies/$KEY_ID" "/usr/share/debsig/keyrings/$KEY_ID"
curl -fsSL --proto '=https' https://downloads.1password.com/linux/debian/debsig/1password.pol \
  | sudo tee "/etc/debsig/policies/$KEY_ID/1password.pol" >/dev/null
[[ -f "/usr/share/debsig/keyrings/$KEY_ID/debsig.gpg" ]] || \
  sudo gpg --dearmor -o "/usr/share/debsig/keyrings/$KEY_ID/debsig.gpg" "$TMP/1password.asc"

# 4. install
sudo apt-get update
sudo apt-get install -y 1password
