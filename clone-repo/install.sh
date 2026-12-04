#!/usr/bin/env bash
# Clone this repo to ~/code/linux-bootstrap so you can edit and push it. Safe to re-run.
# Fetches over HTTPS (public repo, works before your SSH key is on GitHub);
# pushes over SSH (uses your key once it's added to GitHub).
set -euo pipefail

DEST="$HOME/code/linux-bootstrap"
HTTPS_URL=https://github.com/babldev/linux-bootstrap.git
SSH_URL=git@github.com:babldev/linux-bootstrap.git

if [[ -d "$DEST/.git" ]]; then
  echo "linux-bootstrap already cloned at $DEST"
  exit 0
fi
if [[ -e "$DEST" ]]; then
  echo "$DEST exists but isn't a git repo; leaving it alone." >&2
  exit 0
fi

mkdir -p "$HOME/code"
git clone "$HTTPS_URL" "$DEST"
git -C "$DEST" remote set-url --push origin "$SSH_URL"
# This repo's commits always use the personal identity
git -C "$DEST" config user.name "Brady Law"
git -C "$DEST" config user.email bradyl16@gmail.com

echo "Cloned to $DEST (fetch: HTTPS, push: SSH)."
