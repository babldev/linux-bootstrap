# linux-bootstrap

Setup I run on a new Linux laptop (Ubuntu / GNOME).

> **Public repo.** Never commit secrets or sensitive configuration: no tokens, API keys, passwords, SSH/GPG keys, Wi-Fi or VPN configs, work-specific settings, or internal hostnames.

## Bootstrap a fresh Ubuntu machine

Open a terminal and run (asks for your sudo password):

```bash
curl -fsSL https://github.com/babldev/linux-bootstrap/archive/refs/heads/main.tar.gz | tar xz -C /tmp && /tmp/linux-bootstrap-main/bootstrap.sh
```

No curl yet? Use wget, which Ubuntu ships with:

```bash
wget -qO- https://github.com/babldev/linux-bootstrap/archive/refs/heads/main.tar.gz | tar xz -C /tmp && /tmp/linux-bootstrap-main/bootstrap.sh
```

This downloads the latest `main` into `/tmp/linux-bootstrap-main` and runs every step below. Afterwards, check the keyboard remap (thumb+C/V copy and paste) and reconnect any Bluetooth keyboard if it doesn't pick it up.

### Choosing steps

Pass step names to run only those, or `--skip` to leave some out (names from the table below; comma or space separated):

```bash
./bootstrap.sh                       # every step
./bootstrap.sh vscode chrome         # only these
./bootstrap.sh --skip chrome,vscode  # everything except these
./bootstrap.sh --list                # list steps
```

The same arguments work on the curl one-liner, e.g. `... && /tmp/linux-bootstrap-main/bootstrap.sh --skip chrome`.

To edit the repo on that machine, clone it separately (`git` is installed by the bootstrap):

```bash
git clone git@github.com:babldev/linux-bootstrap.git ~/code/linux-bootstrap
```

## Steps

`bootstrap.sh` runs every step below. Safe to re-run; each folder's `install.sh` also works on its own.

| Folder | What it does |
|---|---|
| [packages](packages/) | apt: neovim, cmake, curl, minicom, git, wl-clipboard |
| [git-config](git-config/) | Global git name/email (default Brady Law / bradyl16@gmail.com; existing values kept; override with `GIT_NAME` / `GIT_EMAIL`); aliases `st` `cm` `amend` `co` `br` `pu` |
| [vscode](vscode/) | VS Code from Microsoft's apt repo (auto-updates via apt) |
| [chrome](chrome/) | Google Chrome from Google's .deb (adds Google's apt repo for updates) |
| [mac-like-linux-keyboard](mac-like-linux-keyboard/) | Ctrl beside the space bar, Ctrl+Tab app switching |
| [gnome-settings](gnome-settings/) | Ptyxis terminal bell off; Noto Sans / Noto Sans Mono fonts |
