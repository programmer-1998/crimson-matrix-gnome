#!/usr/bin/env bash
# Crimson Matrix GNOME — Clean Uninstaller
set -euo pipefail

log() { printf "\033[1;31m[crimson-matrix]\033[0m %s\n" "$1"; }

log "Stopping Conky widgets & Matrix rain..."
killall -q conky 2>/dev/null || true
rm -f "$HOME/.config/autostart/conky.desktop"

log "Disabling icon auto-wrapper watcher (if installed)..."
systemctl --user disable --now crimson-icon-wrapper.path 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/crimson-icon-wrapper.path" "$HOME/.config/systemd/user/crimson-icon-wrapper.service"
systemctl --user daemon-reload 2>/dev/null || true

log "Restoring Blur my Shell backups (if present)..."
BMS_DIR="$HOME/.local/share/gnome-shell/extensions/blur-my-shell@aunetx"
if [ -f "$BMS_DIR/stylesheet.css.cmg-bak" ]; then
    mv "$BMS_DIR/stylesheet.css.cmg-bak" "$BMS_DIR/stylesheet.css"
fi
if [ -f "$BMS_DIR/components/lockscreen.js.cmg-bak" ]; then
    mv "$BMS_DIR/components/lockscreen.js.cmg-bak" "$BMS_DIR/components/lockscreen.js"
fi

log "Removing the login guard..."
systemctl --user disable crimson-guard.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/crimson-guard.service"
rm -rf "$HOME/.local/share/crimson-matrix"

log "Removing Crimson Lock lock-screen extension..."
rm -rf "$HOME/.local/share/gnome-shell/extensions/crimson-lock@sina"
CUR=$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo "[]")
case "$CUR" in
    *crimson-lock@sina*)
        python3 - "$CUR" <<'PYEOF' || true
import ast, subprocess, sys
cur = sys.argv[1]
lst = ast.literal_eval(cur) if cur.strip().startswith('[') else []
lst = [x for x in lst if x != 'crimson-lock@sina']
subprocess.run(['gsettings', 'set', 'org.gnome.shell', 'enabled-extensions',
                '[' + ', '.join("'%s'" % x for x in lst) + ']'], check=True)
PYEOF
        ;;
esac

log "Resetting GTK/GNOME theme keys to defaults..."
gsettings reset org.gnome.desktop.interface gtk-theme || true
gsettings reset org.gnome.desktop.interface icon-theme || true
gsettings reset org.gnome.desktop.interface cursor-theme || true
if gsettings list-schemas | grep -q org.gnome.shell.extensions.user-theme; then
    gsettings reset org.gnome.shell.extensions.user-theme name || true
fi

# Restore most recent config backup if available
LATEST_BAK="$(ls -1dt "$HOME"/.config/crimson-matrix-backup-* 2>/dev/null | head -n 1 || true)"
if [ -n "$LATEST_BAK" ]; then
    log "Restoring backed up GTK/Conky configs from $LATEST_BAK..."
    cp -a "$LATEST_BAK"/. "$HOME/"
else
    rm -f "$HOME/.config/gtk-3.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
fi
rm -rf "$HOME/.config/gtk-3.0/macos-controls" "$HOME/.config/gtk-3.0/macos-window-controls.css" \
       "$HOME/.config/gtk-4.0/macos-controls" "$HOME/.config/gtk-4.0/macos-window-controls.css"

rm -f "$HOME/.config/environment.d/60-crimson-qt.conf"
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user --nofilesystem=xdg-config/gtk-3.0 --nofilesystem=xdg-config/gtk-4.0 --nofilesystem=~/.themes || true
    flatpak list --app --columns=application,runtime | while read -r app runtime; do
        case "$runtime" in
            org.kde.*) flatpak override --user --socket=wayland "$app" || true ;;
        esac
    done
fi

log "Removing installed theme, icon pack, cursors, fonts, and Conky files..."
rm -rf "$HOME/.themes/Colloid-Red-Dark" \
       "$HOME/.local/share/icons/Glass-Squircle-Red" \
       "$HOME/.icons/Layan-white-cursors" \
       "$HOME/.local/share/fonts/crimson-matrix" \
       "$HOME/.config/conky/hacker_matrix" \
       "$HOME/.conky/widgets" \
       "$HOME/.conky/conky-startup.sh" \
       "$HOME/Pictures/crimson-matrix-wallpaper.png"

fc-cache -fv "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

log "Done! To undo the system part too: sudo ./scripts/persist-root.sh --remove"
