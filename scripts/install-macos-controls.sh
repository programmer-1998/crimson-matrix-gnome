#!/usr/bin/env bash
# Standalone theme-independent macOS Traffic-Light Window Controls installer
# Installs crisp red/yellow/green circles into ~/.config/gtk-3.0 & gtk-4.0
# (USER CSS priority = 800, overrides ANY GTK/Libadwaita theme!) + Flatpak.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LEFT_ORDER=0

for arg in "$@"; do
    case "$arg" in
        --left) LEFT_ORDER=1 ;;
        -h|--help)
            echo "Usage: ./scripts/install-macos-controls.sh [--left]"
            echo "  --left   Also move window buttons to the left side (close,minimize,maximize:)"
            exit 0
            ;;
    esac
done

for ver in gtk-3.0 gtk-4.0; do
    DEST="$HOME/.config/$ver"
    mkdir -p "$DEST/macos-controls"
    cp "$REPO_DIR/gtk-config/$ver/macos-controls/"*.svg "$DEST/macos-controls/"
    cp "$REPO_DIR/gtk-config/$ver/macos-window-controls.css" "$DEST/macos-window-controls.css"

    GTK_CSS="$DEST/gtk.css"
    touch "$GTK_CSS"
    if ! grep -q 'macos-window-controls.css' "$GTK_CSS"; then
        printf '\n/* Theme-independent macOS Traffic-Light Window Controls */\n@import url("macos-window-controls.css");\n' >> "$GTK_CSS"
    fi
done

if [ -L "$HOME/.config/gtk-4.0/gtk-dark.css" ] || [ ! -e "$HOME/.config/gtk-4.0/gtk-dark.css" ]; then
    ln -sf gtk.css "$HOME/.config/gtk-4.0/gtk-dark.css"
fi

# Share GTK user CSS with Flatpak apps so they get identical traffic lights too
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user \
        --filesystem=xdg-config/gtk-3.0:ro \
        --filesystem=xdg-config/gtk-4.0:ro || true
fi

if [ "$LEFT_ORDER" -eq 1 ]; then
    gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
fi

echo "macOS traffic-light window controls installed for GTK3, GTK4, and Flatpak!"
echo "Reopen apps (or log out/in) to see them everywhere — they persist across any GTK theme."
