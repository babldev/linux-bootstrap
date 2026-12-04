#!/usr/bin/env bash
# Global git identity and aliases. Identity keeps values that are already set, so a work machine's identity isn't overwritten.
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

# Shortcuts. Note: "am" can't be an alias (git's built-in `git am` always wins), so amend is "amend".
git config --global alias.st status
git config --global alias.cm commit
git config --global alias.amend 'commit --amend'
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.pu push
echo "git aliases: st cm amend co br pu"

# First `git push` on a new branch sets its upstream automatically (no `-u origin <branch>` needed)
git config --global push.autoSetupRemote true

# Editor for commit messages (vim runs Neovim when it's installed); new repos start on main
git config --global core.editor vim
git config --global init.defaultBranch main
