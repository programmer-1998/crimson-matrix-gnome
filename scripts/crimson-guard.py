#!/usr/bin/env python3
"""Keep the Crimson Matrix look across updates.

Runs at login, before GNOME Shell starts:
  1. restores appearance settings that an update reset to their defaults
  2. re-reddens Blur my Shell's stylesheet, including an update waiting to be applied

Settings you change yourself are kept: the last non-default value is what gets restored.
"""
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHELL = Path.home() / ".local/share/gnome-shell"
STATE = HERE / "settings.json"
UNIT = Path.home() / ".config/systemd/user/crimson-guard.service"
BMS = "/org/gnome/shell/extensions/blur-my-shell/"

# A path ending in "/" is saved and restored as a whole directory.
KEEP = [
    "/org/gnome/desktop/interface/gtk-theme",
    "/org/gnome/desktop/interface/icon-theme",
    "/org/gnome/desktop/interface/cursor-theme",
    "/org/gnome/desktop/interface/color-scheme",
    "/org/gnome/desktop/background/picture-uri",
    "/org/gnome/desktop/background/picture-uri-dark",
    "/org/gnome/desktop/background/picture-options",
    "/org/gnome/desktop/screensaver/picture-uri",
    "/org/gnome/desktop/wm/preferences/button-layout",
    "/org/gnome/shell/enabled-extensions",
    "/org/gnome/shell/extensions/user-theme/name",
    BMS,
]

def dconf(*args, stdin=None):
    return subprocess.run(["dconf", *args], input=stdin, capture_output=True, text=True, check=True).stdout.strip()


def keep_settings():
    saved = json.loads(STATE.read_text()) if STATE.exists() else {}
    for path in KEEP:
        is_dir = path.endswith("/")
        current = dconf("dump" if is_dir else "read", path)
        if current:
            saved[path] = current
        elif path in saved:
            print("restoring", path)
            if is_dir:
                dconf("load", path, stdin=saved[path] + "\n")
            else:
                dconf("write", path, saved[path])
    STATE.write_text(json.dumps(saved, indent=1))


def patch_blur_my_shell():
    for folder in ("extensions", "extension-updates"):
        css = SHELL / folder / "blur-my-shell@aunetx/stylesheet.css"
        if css.exists() and "#3584e4" in css.read_text().lower():
            subprocess.run([sys.executable, HERE / "patch-bms-css.py", "--css", css], check=True)


def install_unit():
    UNIT.parent.mkdir(parents=True, exist_ok=True)
    UNIT.write_text(f"""[Unit]
Description=Crimson Matrix: keep the look across updates
Before=graphical-session-pre.target

[Service]
Type=oneshot
ExecStart=/usr/bin/python3 "{HERE / Path(__file__).name}"

[Install]
WantedBy=graphical-session-pre.target
""")
    subprocess.run(["systemctl", "--user", "daemon-reload"], check=True)
    subprocess.run(["systemctl", "--user", "enable", UNIT.name], check=True)


if __name__ == "__main__":
    if "--install" in sys.argv:
        install_unit()
    keep_settings()
    patch_blur_my_shell()
