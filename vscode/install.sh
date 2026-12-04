#!/usr/bin/env bash
# VS Code from Microsoft's apt repo, per https://code.visualstudio.com/docs/setup/linux
# (Debian/Ubuntu > manual repo setup). Updates then come through apt.
# Then: official Microsoft extensions only, and built-in AI (Copilot) features off.
# Safe to re-run.
set -euo pipefail

KEYRING=/usr/share/keyrings/microsoft.gpg
SOURCES=/etc/apt/sources.list.d/vscode.sources

if dpkg -s code >/dev/null 2>&1; then
  echo "VS Code already installed."
else
  # Let the code package keep managing its repo entry without prompting
  echo "code code/add-microsoft-repo boolean true" | sudo debconf-set-selections

  sudo apt-get install -y wget gpg

  if [[ ! -f "$KEYRING" ]]; then
    # Microsoft (Release signing) key; check its fingerprint before trusting it
    FINGERPRINT=BC528686B50D79E339D3721CEB3E94ADBE1229CF
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    wget -qO "$TMP/microsoft.asc" https://packages.microsoft.com/keys/microsoft.asc
    fpr=$(gpg --show-keys --with-colons "$TMP/microsoft.asc" | awk -F: '$1=="fpr"{print $10}' | head -1)
    if [[ "$fpr" != "$FINGERPRINT" ]]; then
      echo "Unexpected Microsoft signing key fingerprint: $fpr (expected $FINGERPRINT). Not installing." >&2
      exit 1
    fi
    sudo gpg --dearmor -o "$KEYRING" "$TMP/microsoft.asc"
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
fi

# --- Extensions: official Microsoft only ------------------------------------
EXTENSIONS=(
  ms-python.python      # Python (also pulls in Microsoft's Pylance and debugger)
  ms-vscode.cpptools    # C/C++
)
for ext in "${EXTENSIONS[@]}"; do
  code --install-extension "$ext"
done

# --- Settings: merged into the user settings file, other settings kept -------
SETTINGS="$HOME/.config/Code/User/settings.json"
mkdir -p "$(dirname "$SETTINGS")"
python3 -I - "$SETTINGS" <<'EOF'
import json, os, sys

path = sys.argv[1]
wanted = {
    "chat.disableAIFeatures": True,   # hide Copilot chat, inline suggestions, AI buttons
}

data = {}
if os.path.exists(path) and open(path).read().strip():
    try:
        data = json.load(open(path))
    except json.JSONDecodeError:
        # VS Code allows comments/trailing commas; don't risk rewriting such a file
        print(f"{path} isn't plain JSON (comments?). Add these by hand:")
        for k, v in wanted.items():
            print(f'  "{k}": {json.dumps(v)},')
        sys.exit(0)

changed = {k: v for k, v in wanted.items() if data.get(k) != v}
if changed:
    data.update(changed)
    with open(path, "w") as f:
        json.dump(data, f, indent=4)
        f.write("\n")
    print("VS Code settings set:", ", ".join(changed))
else:
    print("VS Code settings already set.")
EOF
