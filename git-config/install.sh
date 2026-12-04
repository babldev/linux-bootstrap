#!/usr/bin/env bash
# Global git identity. Keeps values that are already set, so a work machine's identity isn't overwritten.
# Override the defaults: GIT_NAME="..." GIT_EMAIL="..." ./git-config/install.sh
set -euo pipefail

GIT_NAME=${GIT_NAME:-Brady Law}
GIT_EMAIL=${GIT_EMAIL:-bradyl16@gmail.com}

set_if_unset() {
  local key=$1 value=$2 current
  current=$(git config --global "$key" || true)
  if [[ -z "$current" ]]; then
    git config --global "$key" "$value"
    echo "git $key = $value"
  else
    echo "git $key already set: $current (left as is)"
  fi
}

set_if_unset user.name "$GIT_NAME"
set_if_unset user.email "$GIT_EMAIL"
