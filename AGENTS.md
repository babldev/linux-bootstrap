# linux-bootstrap (agent notes)

This is a **public** repo. Never add secrets or sensitive configuration: tokens, API keys, passwords, SSH/GPG keys, Wi-Fi/VPN configs, work-specific settings, internal hostnames. If a step needs one, have the script read it at runtime (env var or prompt) instead of storing it here.

Commits use the personal identity (Brady Law <bradyl16@gmail.com>), set in this repo's local git config.

Each folder has an idempotent `install.sh`; `bootstrap.sh` runs them all. Add new steps the same way and list them in README.md.
