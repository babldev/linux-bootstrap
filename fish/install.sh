#!/usr/bin/env bash
# fish shell. Safe to re-run.
#
# Default: Ubuntu's own package (universe), no extra repo needed.
# FISH_PPA=1: use the fish maintainers' PPA for the latest 4.x, as linked from
#   https://fishshell.com/ -> https://launchpad.net/~fish-shell/+archive/ubuntu/release-4
set -euo pipefail

if [[ "${FISH_PPA:-0}" == 1 ]] && ! grep -rqs 'fish-shell/release-4' /etc/apt/sources.list.d/; then
  sudo apt-get install -y software-properties-common   # provides add-apt-repository
  sudo add-apt-repository -y ppa:fish-shell/release-4
  sudo apt-get update
  sudo apt-get install -y fish   # upgrades an existing archive install to the PPA version
elif dpkg -s fish >/dev/null 2>&1; then
  echo "fish already installed: $(fish --version)"
else
  sudo apt-get update
  sudo apt-get install -y fish
fi

fish --version
