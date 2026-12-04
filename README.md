# linux-bootstrap

Setup I run on a new Linux laptop (Ubuntu / GNOME).

> **Public repo.** Never commit secrets or sensitive configuration: no tokens, API keys, passwords, SSH/GPG keys, Wi-Fi or VPN configs, work-specific settings, or internal hostnames.

```bash
./bootstrap.sh
```

Runs every step below. Safe to re-run; each folder's `install.sh` also works on its own.

| Folder | What it does |
|---|---|
| [packages](packages/) | apt: neovim, cmake, curl, minicom, git, wl-clipboard |
| [git-config](git-config/) | Global git name/email (default Brady Law / bradyl16@gmail.com; existing values kept; override with `GIT_NAME` / `GIT_EMAIL`); aliases `st` `cm` `amend` `co` `br` `pu` |
| [vscode](vscode/) | VS Code from Microsoft's apt repo (auto-updates via apt) |
| [chrome](chrome/) | Google Chrome from Google's .deb (adds Google's apt repo for updates) |
| [mac-like-linux-keyboard](mac-like-linux-keyboard/) | Ctrl beside the space bar, Ctrl+Tab app switching |
| [gnome-settings](gnome-settings/) | Ptyxis terminal bell off; Noto Sans / Noto Sans Mono fonts |
