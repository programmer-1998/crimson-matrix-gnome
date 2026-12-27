# Contributing to Crimson Matrix GNOME

Contributions are warmly welcome!

## Adding More Icons to `Glass-Squircle-Red`
1. Run `python3 scripts/wrap-missing-icons.py --dry-run` on your machine to see which apps are missing.
2. Wrap them into `icons/Glass-Squircle-Red/scalable/apps/` (or add clean vector SVG glyphs).
3. Verify valid XML and no broken symlinks:
   ```bash
   python3 -c 'import os, xml.etree.ElementTree as ET; d="icons/Glass-Squircle-Red/scalable/apps"; [ET.parse(os.path.join(d,f)) for f in os.listdir(d) if not os.path.islink(os.path.join(d,f))]; print("All SVGs valid!")'
   ```
4. Submit a Pull Request with a preview screenshot of the new icon(s).

## Improving Resolution & Multi-Distro Support
- Tested on **Zorin OS 18 (Ubuntu 24.04)** and **GNOME Shell 46**.
- PRs adding tested support for GNOME 47/48, Fedora, Arch, Pop!_OS, or 1440p/4K Conky coordinate presets are hugely appreciated!

## Ground Rules
- Never commit personal paths (`/home/<user>`), personal tokens, passwords, or private wallpapers.
- Run `scripts/test-rollback.sh` after changing the installer. New files or settings it writes belong in `scripts/rollback.sh`.
- Only add fonts, icons or images whose license allows redistribution, and list them in `CREDITS.md`.
- Keep `install.sh` and `uninstall.sh` idempotent and safe (`set -euo pipefail`, backups before overwriting).
