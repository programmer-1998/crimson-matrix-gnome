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
SAVED="$ROOT/var/lib/crimson-matrix"   # stock copies of the files the hook edits
LOGIN_BG=/usr/share/backgrounds/crimson-matrix-login.png

if [ "${1:-}" = "--remove" ]; then
    rm -f "$REAPPLY" "$HOOK" "$GREETER" "$ROOT$LOGIN_BG"
    rm -rf "$ROOT/usr/local/share/fonts/crimson-matrix"
    if [ -d "$SAVED" ]; then
        cp -a "$SAVED/usr" "$ROOT/"
        rm -rf "$SAVED"
    else
        echo "No saved originals. To get the stock files back:"
        echo "  sudo apt install --reinstall zorin-desktop-session gnome-shell-extensions"
    fi
    echo "Removed. The stock login screen returns after the next reboot."
    exit 0
fi
[ -f "${1:-}" ] || { echo "Usage: sudo $0 WALLPAPER | --remove" >&2; exit 1; }

install -Dm644 "$1" "$ROOT$LOGIN_BG"

# The login screen cannot read fonts from a home directory
FONTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../fonts"
if [ -d "$FONTS" ]; then
    install -d "$ROOT/usr/local/share/fonts/crimson-matrix"
    install -m644 "$FONTS"/* "$ROOT/usr/local/share/fonts/crimson-matrix/"
fi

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
import json, os, shutil, sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else ""
SHELL = ROOT + "/usr/share/gnome-shell/"
RED = "theme/ZorinRed-Dark/gnome-shell-theme.gresource"


def edit(path, change):
    if not os.path.exists(path):
        return
    with open(path) as f:
        data = json.load(f)
    if change(data):
        # Not edited yet, so this is the package's own version: keep it for --remove
        stock = ROOT + "/var/lib/crimson-matrix" + path[len(ROOT):]
        os.makedirs(os.path.dirname(stock), exist_ok=True)
        shutil.copy2(path, stock)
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
