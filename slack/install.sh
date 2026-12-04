#!/usr/bin/env bash
# Slack from the Snap Store, per https://slack.com/help/articles/212924728-Download-Slack-for-Linux--beta-
# (`sudo snap install slack`; Slack advises against also installing the .deb). Updates come via snap.
# Then two app settings: menu bar auto-hides (Alt shows it), and closing the window quits Slack
# instead of leaving it in the notification area. Safe to re-run.
set -euo pipefail

if snap list slack >/dev/null 2>&1; then
  echo "Slack already installed (updates via snap)."
else
  sudo snap install slack
fi

# Slack keeps these in its own state file, which exists only after Slack has run once,
# and rewrites it on exit, so it must not be running while we edit it.
STATE="$HOME/snap/slack/current/.config/Slack/storage/root-state.json"
if [[ ! -f "$STATE" ]]; then
  echo "Open Slack once, quit it (Ctrl+Q), then re-run: ./bootstrap.sh slack"
  exit 0
fi
if pgrep -x slack >/dev/null; then
  echo "Slack is running. Quit it (Ctrl+Q), then re-run: ./bootstrap.sh slack"
  exit 0
fi

cp "$STATE" "$STATE.bak"
python3 -I - "$STATE" <<'EOF'
import json, sys

path = sys.argv[1]
wanted = {"autoHideMenuBar": True, "runFromTray": False}

try:
    data = json.load(open(path))
except json.JSONDecodeError:
    print("Slack state file isn't plain JSON; leaving it alone.")
    sys.exit(0)

changed = 0
def walk(o):
    global changed
    if isinstance(o, dict):
        for k, v in o.items():
            if k in wanted:
                if v != wanted[k]:
                    o[k] = wanted[k]
                    changed += 1
            else:
                walk(v)
    elif isinstance(o, list):
        for v in o:
            walk(v)

walk(data)
if changed:
    with open(path, "w") as f:
        json.dump(data, f, separators=(",", ":"))
    print(f"Slack settings updated ({changed} value(s)): menu bar auto-hides, no tray on close.")
else:
    print("Slack settings already set.")
EOF
