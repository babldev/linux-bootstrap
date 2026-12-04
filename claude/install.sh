#!/usr/bin/env bash
# Claude Desktop (apt) and Claude Code CLI (native installer). Safe to re-run.
#   Desktop: https://code.claude.com/docs/en/desktop-linux  (Ubuntu 22.04+, beta)
#   CLI:     https://code.claude.com/docs/en/setup
# The desktop app includes Claude Code, but doesn't put `claude` on your terminal PATH,
# so the CLI is installed separately.
set -euo pipefail

# Anthropic's release signing key, as published in the docs
FINGERPRINT=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE

# --- Claude Desktop --------------------------------------------------------
KEYRING=/usr/share/keyrings/claude-desktop-archive-keyring.asc
SOURCES=/etc/apt/sources.list.d/claude-desktop.list

if dpkg -s claude-desktop >/dev/null 2>&1; then
  echo "Claude Desktop already installed (updates via apt upgrade)."
else
  sudo apt-get install -y curl gnupg
  # Check the key in a temp dir before it goes anywhere apt trusts
  KEYFILE=$KEYRING
  if [[ ! -f "$KEYRING" ]]; then
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    curl -fsSL --proto '=https' -o "$TMP/key.asc" https://downloads.claude.ai/claude-desktop/key.asc
    KEYFILE=$TMP/key.asc
  fi
  fprs=$(gpg --show-keys --with-colons "$KEYFILE" | awk -F: '$1=="fpr"{print $10}')
  if [[ "$fprs" != "$FINGERPRINT" ]]; then
    echo "Unexpected Claude Desktop signing key fingerprint(s): $fprs" >&2
    echo "Expected only $FINGERPRINT. Not installing." >&2
    exit 1
  fi
  [[ -f "$KEYRING" ]] || sudo install -m 644 "$KEYFILE" "$KEYRING"
  if [[ ! -f "$SOURCES" ]]; then
    echo "deb [arch=amd64,arm64 signed-by=$KEYRING] https://downloads.claude.ai/claude-desktop/apt/stable stable main" \
      | sudo tee "$SOURCES" >/dev/null
  fi
  sudo apt-get update
  sudo apt-get install -y claude-desktop
fi

# --- Claude Code CLI -------------------------------------------------------
# Native installer: ~/.local/bin/claude, auto-updates in the background.
if [[ -x "$HOME/.local/bin/claude" ]] || command -v claude >/dev/null 2>&1; then
  echo "Claude Code CLI already installed (auto-updates)."
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

# fish doesn't read ~/.profile, so make sure ~/.local/bin is on its PATH
if command -v fish >/dev/null 2>&1; then
  fish -c 'fish_add_path -U ~/.local/bin'
fi

"$HOME/.local/bin/claude" --version || true
