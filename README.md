# linux-bootstrap

Setup I run on a new Linux laptop (Ubuntu / GNOME).

> **Public repo.** Never commit secrets or sensitive configuration: no tokens, API keys, passwords, SSH/GPG keys, Wi-Fi or VPN configs, work-specific settings, or internal hostnames.

## Bootstrap a fresh Ubuntu machine

Open a terminal and run (asks for your sudo password):

```bash
wget -qO- https://github.com/babldev/linux-bootstrap/archive/refs/heads/main.tar.gz | tar xz -C ~ && ~/linux-bootstrap-main/bootstrap.sh
```

Uses wget because Ubuntu ships it by default (curl isn't always installed; the bootstrap installs it).

This downloads the latest `main` into `~/linux-bootstrap-main` (your home folder, not the shared `/tmp`) and shows a checklist of the steps below (all checked except the off-by-default ones; press Enter to run them). Afterwards, check the keyboard remap (thumb+C/V copy and paste) and reconnect any Bluetooth keyboard if it doesn't pick it up.

### What it trusts

Everything is downloaded over HTTPS from the vendor's own servers, per their docs. Third-party apt repos are added only after their signing key's fingerprint matches the one the vendor publishes (Microsoft, 1Password, Anthropic, Docker). Two installs rely on HTTPS alone, as their vendors document: Google Chrome's `.deb` (which then adds Google's signed apt repo) and the Claude Code CLI installer (`curl … | bash`, runs as you, not root). Nothing secret is stored in this repo.

### Choosing steps

Run with no arguments and it shows a checklist of the steps, all checked except those marked *off by default* in the table below: Space toggles one, Enter runs the checked ones (uses `whiptail`, which Ubuntu ships; falls back to a plain prompt). Or choose on the command line and skip the questions (names from the table below):

```bash
./bootstrap.sh                       # checklist (the default)
./bootstrap.sh --all                 # every step (off-by-default ones too), no questions
./bootstrap.sh vscode chrome         # only these
./bootstrap.sh --skip chrome,vscode  # everything except these
./bootstrap.sh -i --skip chrome      # checklist, starting from that selection
./bootstrap.sh --list                # list steps
```

Without a terminal to ask on (output piped, CI), no arguments runs the default steps. Off-by-default steps run when named (`./bootstrap.sh docker`), checked, or with `--all`.

The same arguments work on the wget one-liner, e.g. `... && ~/linux-bootstrap-main/bootstrap.sh --skip chrome`.

The bootstrap also clones this repo to `~/code/linux-bootstrap` (the `clone-repo` step) so you can edit it there. Later runs can use that copy: `cd ~/code/linux-bootstrap && git pull && ./bootstrap.sh`.

## Steps

`bootstrap.sh` runs the steps below in this order. Safe to re-run; each folder's `install.sh` also works on its own.

| Folder | What it does |
|---|---|
| [packages](packages/) | apt: neovim, cmake, build-essential, python3-venv, curl, tio, git, wl-clipboard; adds you to `dialout` for serial ports |
| [git-config](git-config/) | Global git name/email (default Brady Law / bradyl16@gmail.com; existing values kept; override with `GIT_NAME` / `GIT_EMAIL`); aliases `st` `cm` `amend` `co` `br` `pu`; `push.autoSetupRemote`; editor `vim`; default branch `main` |
| [ssh-key](ssh-key/) | Ed25519 SSH key with a passphrase if `~/.ssh/id_ed25519` doesn't exist; prints the public key to add on GitHub (GNOME already runs ssh-agent) |
| [gh](gh/) | GitHub CLI from GitHub's official apt repo (key fingerprints checked; Ubuntu's own `gh` is unofficial and outdated). Then run `gh auth login` |
| [clone-repo](clone-repo/) | Clones this repo to `~/code/linux-bootstrap` (fetch over HTTPS, push over SSH, personal git identity) |
| [fish](fish/) | fish shell from Ubuntu's repo, set as your login shell, `EDITOR`/`VISUAL` = vim; `FISH_PPA=1` uses the fish maintainers' PPA for the latest 4.x |
| [vscode](vscode/) | VS Code from Microsoft's apt repo (auto-updates via apt); official Microsoft Python and C/C++ extensions; AI features off (`chat.disableAIFeatures`) |
| [chrome](chrome/) | Google Chrome from Google's .deb (adds Google's apt repo for updates) |
| [1password](1password/) | 1Password desktop app from 1Password's apt repo (key fingerprint checked, debsig policy per their docs; amd64 only). Then turn on "Integrate with 1Password app" in the browser extension |
| [claude](claude/) | Claude Desktop from Anthropic's apt repo (key fingerprint checked) and the Claude Code CLI (`claude`) via the native installer (auto-updates) |
| [claude-settings](claude-settings/) | Claude Code user settings: auto memory off; always ask (even in auto mode) before `sudo`, package installs (`npm`/`pip`/`uv`…), `npx`-style runners, piping into a shell, `gh` write commands, and editing `.github/workflows/`. Merged into `~/.claude/settings.json`, existing settings kept |
| [slack](slack/) | Slack from the Snap Store (Slack's documented command-line install); menu bar auto-hides, closing the window quits Slack. Settings apply once Slack has been opened and quit; re-run `./bootstrap.sh slack` after first launch |
| [docker](docker/) | *Off by default.* Docker Engine, Buildx and Compose from Docker's apt repo (key fingerprint checked; stops with an error if conflicting packages like `docker.io` or `podman-docker` are installed, rather than removing them); adds you to the `docker` group so `docker` works without sudo (log out and back in; note the group is root-equivalent) |
| [mac-like-linux-keyboard](mac-like-linux-keyboard/) | Ctrl beside the space bar, Ctrl+Tab app switching (laptop keyboard, Logitech MX Keys S, Kinesis Freestyle Edge RGB) |
| [mouse-side-buttons](mouse-side-buttons/) | Turns off the back/forward side buttons on the Logitech USB Laser Mouse (too easy to hit); `./install.sh --undo` restores them |
| [gnome-settings](gnome-settings/) | Ptyxis terminal bell off; Noto Sans / Noto Sans Mono fonts; dock on the right, auto-hide, smaller icons (38px); desktop icons kept arranged from the top-right, drives shown first (at the top), stacked by type, newest first; pinned apps: Files, App Center, Chrome, VS Code, Claude, Slack, Terminal (Ptyxis); Enhanced Tiling off; no drag-to-edge snapping (Super+arrow keys still tile); a single workspace (fixed at 1); Files opens in list view; 12-hour clock; battery percentage in the top bar; touchpad: two-finger right click, press to click (tap to click off); screenshot tool also on Alt+Shift+S, for the MX Keys S screenshot key |
