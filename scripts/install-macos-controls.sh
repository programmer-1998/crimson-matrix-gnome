#!/usr/bin/env bash
# Standalone theme-independent macOS Traffic-Light Window Controls installer
# Installs crisp red/yellow/green circles into ~/.config/gtk-3.0 & gtk-4.0
# (USER CSS priority = 800, overrides ANY GTK/Libadwaita theme!) + Flatpak + Qt.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

STATE="$HOME/.local/state/crimson-matrix"
mkdir -p "$STATE"

case "${1:-}" in
    ""|--left) ;;
    *)
        echo "Usage: ./scripts/install-macos-controls.sh [--left]"
        echo "  --left   Also move window buttons to the left side (close,minimize,maximize:)"
        exit 0
        ;;
esac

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

# Qt draws its own plain buttons on Wayland. Through XWayland, GNOME draws the
# title bar, with the same circles as everywhere else. Applies from the next login.
mkdir -p "$HOME/.config/environment.d"
echo 'QT_QPA_PLATFORM=xcb;wayland' > "$HOME/.config/environment.d/60-crimson-qt.conf"

if command -v flatpak >/dev/null 2>&1; then
    # gtk-3.0/gtk.css imports the theme from ~/.themes, so apps need that too
    flatpak override --user \
        --filesystem=xdg-config/gtk-3.0:ro \
        --filesystem=xdg-config/gtk-4.0:ro \
        --filesystem=~/.themes:ro
    flatpak list --app --columns=application,runtime | while read -r app runtime; do
        case "$runtime" in
            org.kde.*)
                if flatpak info --show-permissions "$app" | grep -q '^sockets=.*[=;]wayland;'; then
                    flatpak override --user --nosocket=wayland "$app"
                    echo "$app" >> "$STATE/flatpak-x11"   # uninstall.sh undoes exactly these
                fi
                ;;
        esac
    done
fi

if [ "${1:-}" = "--left" ]; then
    gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
fi

echo "macOS traffic-light window controls installed for GTK3, GTK4, Qt, and Flatpak!"
echo "Log out and back in to see them everywhere — they persist across any GTK theme."
echo "Chrome/Brave: Settings > Appearance > Use GTK.  VS Code: \"window.titleBarStyle\": \"native\"."
