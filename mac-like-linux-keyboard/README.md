# Mac-like keyboard on Linux (GNOME)

Puts **Ctrl next to the space bar** (where Cmd is on a Mac), so thumb+C/V/T/W work like on macOS. Apps still receive a real Ctrl, so nothing in Linux breaks.

| Physical key       | Before | After |
|--------------------|--------|-------|
| Bottom-left corner | Ctrl   | Super |
| Second key         | Super  | Alt   |
| Left of space      | Alt    | Ctrl  |
| Right of space     | Alt    | Ctrl  |
| Right corner       | Ctrl   | Alt   |

GNOME shortcuts:
- **Ctrl+Tab** switches apps (Super+Tab still works too)
- **Ctrl+`** switches between windows of the same app
- Browser tabs: use **Ctrl+PgUp / Ctrl+PgDn** (Ctrl+Tab now belongs to GNOME)

## Install

```bash
./install.sh
```

Undo with `./install.sh --undo`.

## Covered keyboards

- Built-in laptop keyboards that use standard AT scancodes (most non-Mac laptops; tested on a System76 Darter Pro)
- Logitech MX Keys S (Windows mode), over Bluetooth or a USB receiver
- Kinesis Freestyle Edge RGB (USB)

## New laptop or keyboard?

Check what scancodes it sends first:

```bash
sudo python3 -I keyscan.py
```

It listens on every keyboard and mouse. Press the bottom-row keys left to right. If the codes differ from those in `90-mac-like-modifiers.hwdb`, add a block for that keyboard. Find the name with `grep Name /proc/bus/input/devices`.
