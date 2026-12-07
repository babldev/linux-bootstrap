#!/usr/bin/env python3
# Print scancode + keycode for key and button presses from every keyboard and mouse.
import os, select, struct, re, sys

FMT = "llHHi"
SZ = struct.calcsize(FMT)
EV_KEY, EV_MSC, MSC_SCAN = 1, 4, 4

devs = {}
blocks = open("/proc/bus/input/devices").read().split("\n\n")
for b in blocks:
    name = re.search(r'N: Name="(.*)"', b)
    ev = re.search(r"H: Handlers=.*\b(event\d+)", b)
    handlers = re.search(r"H: Handlers=(.*)", b)
    is_kbd_or_mouse = handlers and re.search(r"\b(kbd|mouse\d+)\b", handlers.group(1))
    if name and ev and is_kbd_or_mouse:
        fd = os.open("/dev/input/" + ev.group(1), os.O_RDONLY)
        devs[fd] = name.group(1)
print("Listening on:", ", ".join(devs.values()))
print("Press each bottom-row key left->right on each keyboard (or a mouse button). Ctrl+C to stop.\n")

pending = {}
try:
    while True:
        r, _, _ = select.select(list(devs), [], [])
        for fd in r:
            data = os.read(fd, SZ * 64)
            for i in range(0, len(data), SZ):
                _, _, t, c, v = struct.unpack(FMT, data[i:i + SZ])
                if t == EV_MSC and c == MSC_SCAN:
                    pending[fd] = v
                elif t == EV_KEY and v == 1:
                    sc = pending.pop(fd, None)
                    print(f"{devs[fd]:40s} scancode={sc:x}  keycode={c}" if sc is not None
                          else f"{devs[fd]:40s} scancode=?  keycode={c}", flush=True)
except KeyboardInterrupt:
    pass
