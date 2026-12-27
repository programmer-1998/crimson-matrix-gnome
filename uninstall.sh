#!/usr/bin/env bash
# Crimson Matrix GNOME — Clean Uninstaller
# Removes what install.sh recorded and puts back the files and settings it replaced.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/rollback.sh
. "$REPO_DIR/scripts/rollback.sh"

log() { printf "\033[1;31m[crimson-matrix]\033[0m %s\n" "$1"; }

if [ ! -e "$STATE/manifest" ]; then
    mkdir -p "$STATE/original"
    adopt_old_install
    if [ ! -e "$STATE/manifest" ]; then
        log "No install record in $STATE, so there is nothing to roll back."
        exit 1
    fi
fi

log "Stopping this project's Conky widgets & Matrix rain..."
stop_conky

log "Disabling the login guard and icon watcher..."
systemctl --user disable crimson-guard.service 2>/dev/null || true
systemctl --user disable --now crimson-icon-wrapper.path 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/crimson-icon-wrapper.path" "$HOME/.config/systemd/user/crimson-icon-wrapper.service"

log "Restoring Blur my Shell's own files..."
BMS_DIR="$HOME/.local/share/gnome-shell/extensions/blur-my-shell@aunetx"
for file in stylesheet.css components/lockscreen.js; do
    if [ -f "$BMS_DIR/$file.cmg-bak" ]; then
        mv "$BMS_DIR/$file.cmg-bak" "$BMS_DIR/$file"
    fi
done

CUR=$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo "[]")
case "$CUR" in
    *crimson-lock@sina*)
        python3 - "$CUR" <<'PYEOF' || true
import ast, subprocess, sys
lst = [x for x in ast.literal_eval(sys.argv[1]) if x != 'crimson-lock@sina']
action = ['set', 'org.gnome.shell', 'enabled-extensions', str(lst)] if lst else ['reset', 'org.gnome.shell', 'enabled-extensions']
subprocess.run(['gsettings', *action], check=True)
PYEOF
        ;;
esac

if command -v flatpak >/dev/null 2>&1; then
    log "Removing this project's Flatpak overrides..."
    OVERRIDES="$HOME/.local/share/flatpak/overrides"
    if [ -f "$OVERRIDES/global" ]; then
        sed -i '/^filesystems=/{s#xdg-config/gtk-[34]\.0:ro;##g;s#~/\.themes:ro;##}' "$OVERRIDES/global"
    fi
    if [ -f "$STATE/flatpak-x11" ]; then
        while read -r app; do
            [ -f "$OVERRIDES/$app" ] && sed -i '/^sockets=/s/!wayland;//' "$OVERRIDES/$app"
        done < "$STATE/flatpak-x11"
    fi
fi

log "Removing launchers that pointed to the themed icons..."
if [ -f "$STATE/launchers" ]; then
    while read -r launcher; do rm -f "$launcher"; done < "$STATE/launchers"
fi

log "Putting your previous files and settings back..."
restore_originals
systemctl --user daemon-reload 2>/dev/null || true
fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

if [ -e /usr/local/sbin/crimson-matrix-reapply ]; then
    log "Rolling back the login screen and system files (needs sudo)..."
    sudo "$REPO_DIR/scripts/persist-root.sh" --remove
fi

mv "$STATE" "$STATE.removed-$(date +%Y%m%d-%H%M%S)"
log "Done! Your original files are also kept in $(dirname "$STATE")/crimson-matrix.removed-*."
log "Log out and back in to finish."
