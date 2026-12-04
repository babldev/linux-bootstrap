#!/usr/bin/env bash
# Ed25519 SSH key for GitHub. Never overwrites an existing key. Safe to re-run.
# The private key stays in ~/.ssh; nothing is written to this repo.
# ssh-agent is not started here: GNOME's keyring (gcr-ssh-agent) already runs one
# for the session and caches the passphrase.
# Override the comment: SSH_KEY_COMMENT="..." ./ssh-key/install.sh
set -euo pipefail

KEY="$HOME/.ssh/id_ed25519"
COMMENT=${SSH_KEY_COMMENT:-bradyl16@gmail.com}

if [[ -f "$KEY" ]]; then
  echo "SSH key already exists: $KEY (left as is)"
  exit 0
fi

install -d -m 700 "$HOME/.ssh"
echo "Creating $KEY. Choose a passphrase (GNOME's keyring remembers it after first use)."
ssh-keygen -t ed25519 -C "$COMMENT" -f "$KEY"

echo
echo "Add this public key at https://github.com/settings/ssh/new :"
echo
cat "$KEY.pub"
echo
