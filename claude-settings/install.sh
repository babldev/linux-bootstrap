#!/usr/bin/env bash
# Claude Code user settings (~/.claude/settings.json), merged from settings.json here:
#  - auto memory off
#  - "ask" rules: always prompt (even in auto mode) before sudo, package installs, npx-style
#    runners, piping into a shell, GitHub write commands via gh, editing GitHub Actions workflows,
#    dd, and docker run --privileged.
# Rules match command text: a guardrail, not a sandbox. Existing settings and rules are kept.
# Docs: https://code.claude.com/docs/en/permissions  Safe to re-run.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
DEST="$HOME/.claude/settings.json"
mkdir -p "$HOME/.claude"

python3 -I - "$HERE/settings.json" "$DEST" <<'EOF'
import json, os, sys

src, dest = sys.argv[1], sys.argv[2]
want = json.load(open(src))

cur = {}
if os.path.exists(dest) and open(dest).read().strip():
    try:
        cur = json.load(open(dest))
    except json.JSONDecodeError:
        print(f"{dest} isn't valid JSON; not touching it. Merge {src} by hand.")
        sys.exit(0)

before = json.dumps(cur, sort_keys=True)
cur["autoMemoryEnabled"] = want["autoMemoryEnabled"]
perms = cur.setdefault("permissions", {})
ask = perms.setdefault("ask", [])
added = [r for r in want["permissions"]["ask"] if r not in ask]
ask.extend(added)

if json.dumps(cur, sort_keys=True) != before:
    with open(dest, "w") as f:
        json.dump(cur, f, indent=2)
        f.write("\n")
    print(f"Claude Code settings updated: auto memory off, {len(added)} ask rule(s) added.")
else:
    print("Claude Code settings already set.")
EOF
