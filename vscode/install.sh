#!/usr/bin/env bash
# VS Code from Microsoft's apt repo, per https://code.visualstudio.com/docs/setup/linux
# (Debian/Ubuntu > manual repo setup). Updates then come through apt. Safe to re-run.
set -euo pipefail

KEYRING=/usr/share/keyrings/microsoft.gpg
SOURCES=/etc/apt/sources.list.d/vscode.sources

if dpkg -s code >/dev/null 2>&1; then
  echo "VS Code already installed."
  exit 0
fi

# Let the code package keep managing its repo entry without prompting
echo "code code/add-microsoft-repo boolean true" | sudo debconf-set-selections

sudo apt-get install -y wget gpg

if [[ ! -f "$KEYRING" ]]; then
  wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor -o "$KEYRING"
fi

if [[ ! -f "$SOURCES" ]]; then
  sudo tee "$SOURCES" >/dev/null <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: $KEYRING
EOF
fi

sudo apt-get update
sudo apt-get install -y code
