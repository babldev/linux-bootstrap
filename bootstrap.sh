#!/usr/bin/env bash
# Set up a new machine by running the steps in this repo. Safe to re-run.
#
#   ./bootstrap.sh                       run every step
#   ./bootstrap.sh vscode chrome         run only these steps
#   ./bootstrap.sh --skip chrome,vscode  run every step except these
#   ./bootstrap.sh --list                list steps
set -euo pipefail
cd "$(dirname "$0")"

# Run order
STEPS=(
  packages
  git-config
  ssh-key
  gh
  clone-repo
  fish
  vscode
  chrome
  1password
  claude
  claude-settings
  slack
  mac-like-linux-keyboard
  gnome-settings
)

usage() {
  sed -n '2,8s/^# \{0,1\}//p' "$0"
  echo
  echo "Steps: ${STEPS[*]}"
}

is_step() {
  local s
  for s in "${STEPS[@]}"; do [[ "$s" == "$1" ]] && return 0; done
  return 1
}

only=() skip=()
while (($#)); do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -l|--list) printf '%s\n' "${STEPS[@]}"; exit 0 ;;
    -s|--skip)
      [[ $# -ge 2 ]] || { echo "--skip needs a value" >&2; exit 2; }
      IFS=, read -ra more <<<"$2"; skip+=("${more[@]}"); shift 2 ;;
    --skip=*) IFS=, read -ra more <<<"${1#*=}"; skip+=("${more[@]}"); shift ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) IFS=, read -ra more <<<"$1"; only+=("${more[@]}"); shift ;;
  esac
done

for s in ${only[@]+"${only[@]}"} ${skip[@]+"${skip[@]}"}; do
  is_step "$s" || { echo "Unknown step: $s (steps: ${STEPS[*]})" >&2; exit 2; }
done

in_list() {
  local needle=$1 x; shift
  for x in "$@"; do [[ "$x" == "$needle" ]] && return 0; done
  return 1
}

ran=()
for s in "${STEPS[@]}"; do
  if ((${#only[@]})) && ! in_list "$s" "${only[@]}"; then continue; fi
  if ((${#skip[@]})) && in_list "$s" "${skip[@]}"; then continue; fi
  echo "==> $s"
  "./$s/install.sh"
  ran+=("$s")
done

echo "Bootstrap done: ${ran[*]:-nothing to run}"
