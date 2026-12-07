#!/usr/bin/env bash
# Docker Engine from Docker's official apt repo, per https://docs.docker.com/engine/install/ubuntu/
# (Install using the apt repository), then adds you to the docker group so `docker` works
# without sudo, per https://docs.docker.com/engine/install/linux-postinstall/.
# Note: the docker group grants root-level privileges.
# Safe to re-run.
set -euo pipefail

KEY_URL=https://download.docker.com/linux/ubuntu/gpg
KEYRING=/etc/apt/keyrings/docker.asc
SOURCES=/etc/apt/sources.list.d/docker.sources
# Docker's apt signing key (published in Docker's install docs)
FINGERPRINT=9DC858229FC7DD38854AE2D88D81803C0EBFCD88
PACKAGES=(docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)
# Unofficial packages that conflict with Docker Engine (from the install page)
CONFLICTS=(docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc)

installed=1
for p in "${PACKAGES[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || installed=0; done

if ((installed)) && [[ -f "$SOURCES" ]]; then
  echo "Docker already installed: $(docker --version) (updates via apt upgrade)."
else
  # 1. Stop if conflicting packages are installed; removing them is left to you
  found=()
  for p in "${CONFLICTS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 && found+=("$p"); done
  if ((${#found[@]})); then
    echo "These installed packages conflict with Docker Engine: ${found[*]}" >&2
    echo "Remove them yourself, then re-run this step (images/volumes in /var/lib/docker are kept):" >&2
    echo "  sudo apt-get remove ${found[*]}" >&2
    exit 1
  fi

  sudo apt-get update
  sudo apt-get install -y ca-certificates curl gpg

  # 2. Docker's GPG key, checked against the known fingerprint before trusting it
  if [[ ! -f "$KEYRING" ]]; then
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    curl -fsSL --proto '=https' -o "$TMP/docker.asc" "$KEY_URL"
    fpr=$(gpg --show-keys --with-colons "$TMP/docker.asc" | awk -F: '$1=="fpr"{print $10}' | head -1)
    if [[ "$fpr" != "$FINGERPRINT" ]]; then
      echo "Unexpected Docker signing key fingerprint: $fpr (expected $FINGERPRINT). Not installing." >&2
      exit 1
    fi
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo install -m 0644 "$TMP/docker.asc" "$KEYRING"
  fi

  # 3. apt source
  if [[ ! -f "$SOURCES" ]]; then
    sudo tee "$SOURCES" >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: $KEYRING
EOF
  fi

  # 4. install (the service starts on boot by default on Ubuntu)
  sudo apt-get update
  sudo apt-get install -y "${PACKAGES[@]}"
fi

# 5. Run docker without sudo: join the docker group
sudo groupadd -f docker
if id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
  echo "$USER already in docker group."
else
  sudo usermod -aG docker "$USER"
  echo "Added $USER to the docker group. Log out and back in (or run 'newgrp docker') to use docker without sudo."
fi
