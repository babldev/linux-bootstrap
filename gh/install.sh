#!/usr/bin/env bash
# GitHub CLI (gh) from GitHub's official apt repo, per
# https://github.com/cli/cli/blob/trunk/docs/install_linux.md (Debian/Ubuntu, "Recommended (Official)").
# Not Ubuntu's own `gh` package: GitHub lists it as unofficial, and its 2.45/2.46 versions are broken.
# After installing, sign in once with: gh auth login
# Safe to re-run.
set -euo pipefail

KEYRING=/etc/apt/keyrings/githubcli-archive-keyring.gpg
SOURCES=/etc/apt/sources.list.d/github-cli.list
# Fingerprints published at the top of the install doc
FINGERPRINTS="2C6106201985B60E6C7AC87323F3D4EA75716059 7F38BBB59D064DBCB3D84D725612B36462313325"

if dpkg -s gh >/dev/null 2>&1 && [[ -f "$SOURCES" ]]; then
  echo "GitHub CLI already installed: $(gh --version | head -1)"
  exit 0
fi

if [[ ! -f "$KEYRING" ]]; then
  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT
  curl -fsSL --proto '=https' -o "$TMP/gh.gpg" https://cli.github.com/packages/githubcli-archive-keyring.gpg
  fprs=$(gpg --show-keys --with-colons "$TMP/gh.gpg" \
    | awk -F: '$1=="pub"{p=1} $1=="fpr"&&p{print $10; p=0}' | sort | paste -sd' ')
  if [[ "$fprs" != "$FINGERPRINTS" ]]; then
    echo "Unexpected GitHub CLI signing key fingerprint(s): $fprs (expected $FINGERPRINTS). Not installing." >&2
    exit 1
  fi
  sudo mkdir -p -m 755 /etc/apt/keyrings
  sudo install -m 644 "$TMP/gh.gpg" "$KEYRING"
fi

[[ -f "$SOURCES" ]] || echo "deb [arch=$(dpkg --print-architecture) signed-by=$KEYRING] https://cli.github.com/packages stable main" \
  | sudo tee "$SOURCES" >/dev/null

sudo apt-get update
sudo apt-get install -y gh   # also replaces Ubuntu's older gh if it was installed

echo "Sign in to GitHub with: gh auth login"
