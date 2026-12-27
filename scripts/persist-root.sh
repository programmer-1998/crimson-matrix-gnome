#!/usr/bin/env bash
# System half of the theme: login wallpaper, Zorin fallback theme and lock-screen
# theming, plus an apt hook that puts them back after every package update.
# Usage: sudo ./scripts/persist-root.sh /path/to/wallpaper.png
#        sudo ./scripts/persist-root.sh --remove
set -euo pipefail

ROOT="${CRIMSON_ROOT:-}"   # tests point this at a scratch directory
REAPPLY="$ROOT/usr/local/sbin/crimson-matrix-reapply"
HOOK="$ROOT/etc/apt/apt.conf.d/99crimson-matrix"
GREETER="$ROOT/usr/share/gdm/dconf/95-crimson-matrix"
LOGIN_BG=/usr/share/backgrounds/crimson-matrix-login.png

if [ "${1:-}" = "--remove" ]; then
    rm -f "$REAPPLY" "$HOOK" "$GREETER" "$ROOT$LOGIN_BG"
    echo "Removed. zorin.json and user-theme return to stock with their next package update."
    exit 0
fi
[ -f "${1:-}" ] || { echo "Usage: sudo $0 WALLPAPER | --remove" >&2; exit 1; }

install -Dm644 "$1" "$ROOT$LOGIN_BG"

# Ubuntu-based GDM reads its background from com.ubuntu.login-screen and ignores
# org.gnome.desktop.background. GDM compiles this folder on every start, and no
# package owns this file, so updates leave it alone.
if [ -d "$ROOT/usr/share/gdm/dconf" ]; then
    cat > "$GREETER" <<CONF
[com/ubuntu/login-screen]
background-picture-uri='file://$LOGIN_BG'
background-size='cover'
CONF
fi

install -d "$(dirname "$REAPPLY")"
cat > "$REAPPLY" <<'PY'
#!/usr/bin/python3
"""Re-apply Crimson Matrix edits to files that package updates overwrite."""
import json, os, sys

SHELL = (sys.argv[1] if len(sys.argv) > 1 else "") + "/usr/share/gnome-shell/"
RED = "theme/ZorinRed-Dark/gnome-shell-theme.gresource"


def edit(path, change):
    if not os.path.exists(path):
        return
    with open(path) as f:
        data = json.load(f)
    if change(data):
        with open(path + ".cmg-new", "w") as f:
            json.dump(data, f, indent=2)
        os.replace(path + ".cmg-new", path)
        print("crimson-matrix: re-applied", path)


def red_fallback(mode):
    if mode.get("themeResourceName") == RED or not os.path.exists(SHELL + RED):
        return False
    mode["themeResourceName"] = RED
    return True


def theme_lock_screen(meta):
    modes = meta.setdefault("session-modes", ["user"])
    if "unlock-dialog" in modes:
        return False
    modes.append("unlock-dialog")
    return True


edit(SHELL + "modes/zorin.json", red_fallback)
edit(SHELL + "extensions/user-theme@gnome-shell-extensions.gcampax.github.com/metadata.json", theme_lock_screen)
PY
chmod 755 "$REAPPLY"
"$REAPPLY" "$ROOT"

if [ -d "$ROOT/etc/apt/apt.conf.d" ]; then
    echo 'DPkg::Post-Invoke { "/usr/local/sbin/crimson-matrix-reapply || true"; };' > "$HOOK"
fi
echo "Done. The login wallpaper shows after the next reboot."
