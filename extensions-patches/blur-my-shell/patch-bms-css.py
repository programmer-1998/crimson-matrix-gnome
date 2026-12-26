#!/usr/bin/env python3
"""
patch-bms-css.py — Version-agnostic Blur my Shell crimson accent patcher.

Replaces GNOME default blue accent values with the Crimson Matrix palette and
removes unsupported `-st-accent-*` declarations on GNOME Shell 46 so Quick
Settings toggles and popups stay consistently red across extension updates.
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
from pathlib import Path

REPLACEMENTS = {
    "#3584e4": "#e01b24",
    "#3584E4": "#e01b24",
    "#468ee6": "#f54e42",
    "#5d9ce9": "#f65f54",
    "#327bd4": "#c01c28",
    "#64a0ea": "#f54e42",
    "#7baeed": "#f65f54",
    "#4b92e7": "#f54e42",
    "#1c71d8": "#c01c28",
    "#15539e": "#a51d2d",
    "rgba(53, 132, 228,": "rgba(224, 27, 36,",
}


def detect_gnome_major() -> int:
    try:
        out = subprocess.check_output(["gnome-shell", "--version"], text=True, stderr=subprocess.DEVNULL)
        m = re.search(r"(\d+)", out)
        if m:
            return int(m.group(1))
    except Exception:
        pass
    return 46


def main() -> None:
    ap = argparse.ArgumentParser(description="Patch Blur my Shell stylesheet.css to crimson red accents.")
    ap.add_argument(
        "--css",
        type=Path,
        default=Path.home() / ".local/share/gnome-shell/extensions/blur-my-shell@aunetx/stylesheet.css",
        help="Path to Blur my Shell stylesheet.css",
    )
    ap.add_argument("--keep-accent-vars", action="store_true", help="Do not remove -st-accent-* lines.")
    args = ap.parse_args()

    if not args.css.is_file():
        raise SystemExit(f"ERROR: stylesheet not found at {args.css}")

    backup = args.css.with_suffix(".css.cmg-bak")
    if not backup.exists():
        shutil.copy2(args.css, backup)

    gnome_major = detect_gnome_major()
    strip_accent = (gnome_major < 47) and not args.keep_accent_vars

    lines = args.css.read_text(encoding="utf-8").splitlines(keepends=True)
    out_lines: list[str] = []
    removed = 0
    replaced = 0

    for line in lines:
        if strip_accent and ("-st-accent-color" in line or "-st-accent-fg-color" in line):
            removed += 1
            continue
        new_line = line
        for old, new in REPLACEMENTS.items():
            if old in new_line:
                new_line = new_line.replace(old, new)
                replaced += 1
        out_lines.append(new_line)

    args.css.write_text("".join(out_lines), encoding="utf-8")
    print(f"Patched {args.css} (GNOME {gnome_major}): {replaced} blue→red swaps, {removed} -st-accent-* lines removed.")


if __name__ == "__main__":
    main()
