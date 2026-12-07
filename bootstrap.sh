#!/usr/bin/env bash
# Set up a new machine by running the steps in this repo. Safe to re-run.
#
#   ./bootstrap.sh                       pick steps from a checklist (default steps checked)
#   ./bootstrap.sh --all                 run every step, off-by-default ones too, no questions
#   ./bootstrap.sh vscode chrome         run only these steps
#   ./bootstrap.sh --skip chrome,vscode  run every step except these
#   ./bootstrap.sh -i --skip chrome      checklist, starting from that selection
#   ./bootstrap.sh --list                list steps
# With no terminal to ask on (piped, CI), no arguments means the default steps.
# Steps marked "off" below run only when named, checked, or with --all.
set -euo pipefail
cd "$(dirname "$0")"

# Run order, with a short description for the checklist, and "off" for steps not selected by default
STEPS=() DESCS=() OFF=()
while IFS='|' read -r name desc default; do
  STEPS+=("$name") DESCS+=("$desc")
  [[ ${default-} == off ]] && OFF+=("$name")
done <<'EOF'
packages|Base apt packages, dialout group
git-config|Global git identity and aliases
ssh-key|Ed25519 SSH key
gh|GitHub CLI
clone-repo|Clone this repo to ~/code
fish|fish shell as login shell
vscode|VS Code, extensions, AI off
chrome|Google Chrome
1password|1Password desktop app
claude|Claude Desktop and Claude Code
claude-settings|Claude Code user settings
slack|Slack (snap)
docker|Docker Engine, docker group (no sudo)|off
mac-like-linux-keyboard|Mac-like keyboard remap
mouse-side-buttons|Turn off mouse back/forward buttons
gnome-settings|GNOME dock, fonts, touchpad, etc.
EOF

usage() {
  sed -n '2,11s/^# \{0,1\}//p' "$0"
  echo
  echo "Steps: ${STEPS[*]}"
}

is_step() {
  local s
  for s in "${STEPS[@]}"; do [[ "$s" == "$1" ]] && return 0; done
  return 1
}

only=() skip=() mode=auto
while (($#)); do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -l|--list) printf '%s\n' "${STEPS[@]}"; exit 0 ;;
    -a|--all|-y|--yes) mode=all; shift ;;
    -i|--interactive) mode=interactive; shift ;;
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

# Steps selected by the arguments (the default ones if none were named)
selected=()
for s in "${STEPS[@]}"; do
  if [[ $mode != all ]] && ((${#only[@]})) && ! in_list "$s" "${only[@]}"; then continue; fi
  if [[ $mode != all ]] && ! ((${#only[@]})) && in_list "$s" ${OFF[@]+"${OFF[@]}"}; then continue; fi
  if ((${#skip[@]})) && in_list "$s" "${skip[@]}"; then continue; fi
  selected+=("$s")
done

# Ask only when nothing was chosen on the command line (or -i), and there's a terminal
if [[ $mode == auto ]] && ! ((${#only[@]} + ${#skip[@]})) && [[ -t 0 && -t 1 ]]; then
  mode=interactive
fi
if [[ $mode == interactive ]]; then
  [[ -t 0 && -t 1 ]] || { echo "--interactive needs a terminal" >&2; exit 2; }
  if command -v whiptail >/dev/null; then
    items=()
    for i in "${!STEPS[@]}"; do
      if in_list "${STEPS[$i]}" ${selected[@]+"${selected[@]}"}; then on=ON; else on=OFF; fi
      items+=("${STEPS[$i]}" "${DESCS[$i]}" "$on")
    done
    rows=$(( $(tput lines 2>/dev/null || echo 24) - 8 ))
    ((rows > ${#STEPS[@]})) && rows=${#STEPS[@]}
    ((rows < 5)) && rows=5
    if ! choice=$(whiptail --title "linux-bootstrap" --separate-output \
        --checklist "Space toggles a step, Enter runs the checked ones." \
        $((rows + 8)) 72 "$rows" "${items[@]}" 3>&1 1>&2 2>&3); then
      echo "Cancelled; nothing run."
      exit 1
    fi
    mapfile -t selected <<<"$choice"
    [[ ${selected[0]-} ]] || selected=()
  else
    # Plain prompt fallback
    for i in "${!STEPS[@]}"; do
      if in_list "${STEPS[$i]}" ${selected[@]+"${selected[@]}"}; then on='x'; else on=' '; fi
      printf '  [%s] %2d %-24s %s\n' "$on" $((i + 1)) "${STEPS[$i]}" "${DESCS[$i]}"
    done
    read -rp "Enter to run the [x] steps, or list the steps to run (numbers or names): " answer
    if [[ -n $answer ]]; then
      selected=()
      for a in ${answer//,/ }; do
        if [[ $a =~ ^[0-9]+$ ]] && ((a >= 1 && a <= ${#STEPS[@]})); then a=${STEPS[$((a - 1))]}; fi
        is_step "$a" || { echo "Unknown step: $a" >&2; exit 2; }
        selected+=("$a")
      done
    fi
  fi
fi

ran=()
for s in "${STEPS[@]}"; do
  in_list "$s" ${selected[@]+"${selected[@]}"} || continue
  echo "==> $s"
  "./$s/install.sh"
  ran+=("$s")
done

echo "Bootstrap done: ${ran[*]:-nothing to run}"
