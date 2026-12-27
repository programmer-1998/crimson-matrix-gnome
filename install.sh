#!/usr/bin/env bash
# =============================================================================
#  Crimson Matrix GNOME — Automated Installer
#  Sets up wallpaper, fonts, Colloid-Red-Dark theme, Glass-Squircle-Red icons
#  (9,000+ SVGs + auto-wrapper fallback), Layan cursors, GTK3/4 translucency,
#  Conky HUD + 25 FPS Lua/Cairo Matrix rain, Blur my Shell patches, & GDM.
# =============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/crimson-matrix-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
SKIP_PACKAGES=0
SKIP_GDM=0
FALLBACK_MODE="monogram"
WATCH_ICONS=0

usage() {
    cat <<EOF
Usage: ./install.sh [OPTIONS]

Options:
  --skip-packages     Skip installing apt/dnf/pacman dependencies
  --skip-gdm          Skip GDM login screen & Zorin OS system-mode tweaks (no sudo for GDM)
  --blank-fallback    Use blank dark glass squircles (instead of monograms) for apps with no icon
  --watch-icons       Install a systemd user watcher to auto-wrap icons of future app installs
  --dry-run           Show what would be done without making changes
  -h, --help          Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --skip-packages) SKIP_PACKAGES=1 ;;
        --skip-gdm) SKIP_GDM=1 ;;
        --blank-fallback) FALLBACK_MODE="blank" ;;
        --watch-icons) WATCH_ICONS=1 ;;
        --dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $arg"; usage; exit 1 ;;
    esac
done

run_cmd() {
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "[DRY-RUN] $*"
    else
        "$@"
    fi
}

log() {
    printf "\033[1;31m[crimson-matrix]\033[0m %s\n" "$1"
}

warn() {
    printf "\033[1;33m[warning]\033[0m %s\n" "$1"
}

backup_if_exists() {
    local target="$1"
    if [ -e "$target" ]; then
        local rel="${target#$HOME/}"
        run_cmd mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        run_cmd cp -a "$target" "$BACKUP_DIR/$rel"
    fi
}

echo ""
echo "  ╔══════════════════════════════════════════════════════╗"
echo "  ║           CRIMSON MATRIX GNOME INSTALLER            ║"
echo "  ║   Cyber-Red Rice • Matrix Rain • 9,000+ SVG Icons   ║"
echo "  ╚══════════════════════════════════════════════════════╝"
echo ""

# 1. Check desktop environment
if ! command -v gnome-shell >/dev/null 2>&1; then
    warn "gnome-shell not found on PATH. This setup targets GNOME Shell 46+."
else
    log "Detected $(gnome-shell --version) (session: ${DESKTOP_SESSION:-unknown})"
fi

# 2. Install system packages
if [ "$SKIP_PACKAGES" -eq 0 ]; then
    log "Installing system dependencies..."
    if command -v apt-get >/dev/null 2>&1; then
        run_cmd sudo apt-get update -qq
        run_cmd sudo apt-get install -y \
            conky-all \
            fonts-jetbrains-mono \
            fonts-inter \
            dconf-cli \
            gnome-shell-extensions \
            python3-pil \
            python3-numpy \
            librsvg2-bin \
            lm-sensors \
            gtk-update-icon-cache
    elif command -v dnf >/dev/null 2>&1; then
        run_cmd sudo dnf install -y \
            conky \
            jetbrains-mono-fonts \
            inter-fonts \
            dconf \
            gnome-shell-extension-user-theme \
            python3-pillow \
            python3-numpy \
            librsvg2-tools \
            lm_sensors \
            gtk-update-icon-cache
    elif command -v pacman >/dev/null 2>&1; then
        run_cmd sudo pacman -S --needed --noconfirm \
            conky \
            ttf-jetbrains-mono \
            inter-font \
            dconf \
            gnome-shell-extensions \
            python-pillow \
            python-numpy \
            librsvg \
            lm_sensors \
            gtk-update-icon-cache
    else
        warn "Unsupported package manager. Install conky (with Lua/Cairo), JetBrains Mono, Inter, dconf, python3-pil, python3-numpy, and librsvg manually."
    fi
fi

# 3. Wallpaper
log "Installing wallpaper..."
WP_DEST="$HOME/Pictures/crimson-matrix-wallpaper.png"
run_cmd mkdir -p "$HOME/Pictures"
run_cmd cp "$REPO_DIR/wallpaper/wallpaper.png" "$WP_DEST"

# 4. Custom fonts
log "Installing custom display fonts (Orore, Anurati, Sportrop, Laconic, Bebas Neue)..."
run_cmd mkdir -p "$HOME/.local/share/fonts/crimson-matrix"
run_cmd cp "$REPO_DIR"/fonts/* "$HOME/.local/share/fonts/crimson-matrix/"
if [ "$SKIP_GDM" -eq 0 ]; then
    run_cmd sudo mkdir -p /usr/local/share/fonts/crimson-matrix
    run_cmd sudo cp "$REPO_DIR"/fonts/* /usr/local/share/fonts/crimson-matrix/
    run_cmd sudo fc-cache -fv >/dev/null 2>&1 || true
fi
run_cmd fc-cache -fv "$HOME/.local/share/fonts" >/dev/null 2>&1 || true

# 5. Theme, Icon Pack & Cursors
log "Installing Colloid-Red-Dark theme, Glass-Squircle-Red icons (9,000+ SVGs), and Layan cursors..."
run_cmd mkdir -p "$HOME/.themes" "$HOME/.local/share/icons" "$HOME/.icons"
run_cmd rm -rf "$HOME/.themes/Colloid-Red-Dark"
run_cmd cp -a "$REPO_DIR/themes/Colloid-Red-Dark" "$HOME/.themes/"
run_cmd rm -rf "$HOME/.local/share/icons/Glass-Squircle-Red"
run_cmd cp -a "$REPO_DIR/icons/Glass-Squircle-Red" "$HOME/.local/share/icons/"
run_cmd rm -rf "$HOME/.icons/Layan-white-cursors"
run_cmd cp -a "$REPO_DIR/icons/Layan-white-cursors" "$HOME/.icons/"

# 6. Auto-wrap any missing local app icons into Glass-Squircle-Red
log "Scanning installed apps and wrapping any missing icons (fallback: $FALLBACK_MODE)..."
if [ "$DRY_RUN" -eq 1 ]; then
    python3 "$REPO_DIR/scripts/wrap-missing-icons.py" --fallback "$FALLBACK_MODE" --dry-run || true
else
    python3 "$REPO_DIR/scripts/wrap-missing-icons.py" --fallback "$FALLBACK_MODE" --rewrite-desktop
    if [ "$WATCH_ICONS" -eq 1 ]; then
        python3 "$REPO_DIR/scripts/wrap-missing-icons.py" --install-watcher
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$HOME/.local/share/icons/Glass-Squircle-Red" >/dev/null 2>&1 || true
    fi
fi

# 7. GTK3 & GTK4 Translucency CSS + theme-independent macOS Traffic-Light Controls
log "Installing GTK3/GTK4 frosted glass CSS & macOS window controls (with backup to $BACKUP_DIR)..."
backup_if_exists "$HOME/.config/gtk-3.0/gtk.css"
backup_if_exists "$HOME/.config/gtk-4.0/gtk.css"
run_cmd mkdir -p "$HOME/.config/gtk-3.0/macos-controls" "$HOME/.config/gtk-4.0/macos-controls"
if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] Template __HOME__ -> $HOME in gtk-3.0/gtk.css, copy gtk-4.0/gtk.css, and install macos-controls/"
else
    sed "s|__HOME__|$HOME|g" "$REPO_DIR/gtk-config/gtk-3.0/gtk.css" > "$HOME/.config/gtk-3.0/gtk.css"
    cp "$REPO_DIR/gtk-config/gtk-4.0/gtk.css" "$HOME/.config/gtk-4.0/gtk.css"
    cp "$REPO_DIR/gtk-config/gtk-3.0/macos-window-controls.css" "$HOME/.config/gtk-3.0/"
    cp "$REPO_DIR/gtk-config/gtk-4.0/macos-window-controls.css" "$HOME/.config/gtk-4.0/"
    cp "$REPO_DIR/gtk-config/gtk-3.0/macos-controls/"*.svg "$HOME/.config/gtk-3.0/macos-controls/"
    cp "$REPO_DIR/gtk-config/gtk-4.0/macos-controls/"*.svg "$HOME/.config/gtk-4.0/macos-controls/"
    ln -sf gtk.css "$HOME/.config/gtk-4.0/gtk-dark.css"
    if command -v flatpak >/dev/null 2>&1; then
        flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro || true
    fi
fi

# 8. Conky HUD & Live Hacker Matrix Stream
log "Installing Conky HUD widgets and Ruby-Red Matrix rain..."
backup_if_exists "$HOME/.conky/conky-startup.sh"
backup_if_exists "$HOME/.config/conky/hacker_matrix/conky.conf"
backup_if_exists "$HOME/.config/autostart/conky.desktop"
run_cmd mkdir -p "$HOME/.conky/widgets" "$HOME/.config/conky/hacker_matrix" "$HOME/.config/autostart"
run_cmd cp "$REPO_DIR"/conky/widgets/*.conkyrc "$HOME/.conky/widgets/"
run_cmd cp "$REPO_DIR/conky/hacker_matrix/hacker_stream.lua" "$HOME/.config/conky/hacker_matrix/"
run_cmd cp "$REPO_DIR/conky/conky-startup.sh" "$HOME/.conky/conky-startup.sh"
run_cmd chmod +x "$HOME/.conky/conky-startup.sh"

if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] Template __HOME__ -> $HOME in conky.conf and conky.desktop"
else
    sed "s|__HOME__|$HOME|g" "$REPO_DIR/conky/hacker_matrix/conky.conf" > "$HOME/.config/conky/hacker_matrix/conky.conf"
    sed "s|__HOME__|$HOME|g" "$REPO_DIR/conky/autostart/conky.desktop" > "$HOME/.config/autostart/conky.desktop"
fi

# 9. GNOME Settings & Extensions
log "Applying GNOME theme, icon, cursor, font, and wallpaper settings..."
run_cmd gsettings set org.gnome.desktop.interface gtk-theme 'Colloid-Red-Dark'
run_cmd gsettings set org.gnome.desktop.interface icon-theme 'Glass-Squircle-Red'
run_cmd gsettings set org.gnome.desktop.interface cursor-theme 'Layan-white-cursors'
run_cmd gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
run_cmd gsettings set org.gnome.desktop.interface font-name 'Inter 10'
run_cmd gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrains Mono 10'
run_cmd gsettings set org.gnome.desktop.background picture-uri "file://$WP_DEST"
run_cmd gsettings set org.gnome.desktop.background picture-uri-dark "file://$WP_DEST"
run_cmd gsettings set org.gnome.desktop.background picture-options 'zoom'
run_cmd gsettings set org.gnome.desktop.screensaver picture-uri "file://$WP_DEST"

if command -v gnome-extensions >/dev/null 2>&1; then
    run_cmd gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com || warn "Install User Themes extension to theme GNOME Shell."
fi
if [ "$DRY_RUN" -eq 0 ] && gsettings list-schemas | grep -q org.gnome.shell.extensions.user-theme; then
    gsettings set org.gnome.shell.extensions.user-theme name 'Colloid-Red-Dark'
fi

# 10. Blur my Shell configuration & patches
BMS_DIR="$HOME/.local/share/gnome-shell/extensions/blur-my-shell@aunetx"
if [ -d "$BMS_DIR" ]; then
    log "Configuring & patching Blur my Shell for crimson accents and unblurred lockscreen..."
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "[DRY-RUN] dconf load /org/gnome/shell/extensions/blur-my-shell/ < dconf/blur-my-shell.dconf"
        echo "[DRY-RUN] python3 extensions-patches/blur-my-shell/patch-bms-css.py"
    else
        dconf load /org/gnome/shell/extensions/blur-my-shell/ < "$REPO_DIR/dconf/blur-my-shell.dconf"
        python3 "$REPO_DIR/extensions-patches/blur-my-shell/patch-bms-css.py" --css "$BMS_DIR/stylesheet.css"

        # Apply unblurred lockscreen.js patch only if StaticBlur/UnlockDialog layout matches
        if grep -q "UnlockDialog.prototype._createBackground" "$BMS_DIR/components/lockscreen.js" 2>/dev/null; then
            [ ! -f "$BMS_DIR/components/lockscreen.js.cmg-bak" ] && cp "$BMS_DIR/components/lockscreen.js" "$BMS_DIR/components/lockscreen.js.cmg-bak"
            cp "$REPO_DIR/extensions-patches/blur-my-shell/lockscreen.js" "$BMS_DIR/components/lockscreen.js"
        else
            warn "Blur my Shell lockscreen.js structure differs on this version; leaving it untouched."
        fi
        gnome-extensions enable blur-my-shell@aunetx || true
        gnome-extensions disable blur-my-shell@aunetx && sleep 1 && gnome-extensions enable blur-my-shell@aunetx || true
    fi
else
    warn "Blur my Shell extension not found at $BMS_DIR."
    warn "Install it via Extension Manager (https://extensions.gnome.org/extension/3193/blur-my-shell/), then re-run ./install.sh --skip-packages --skip-gdm"
fi

# 10b. Crimson Lock — Matrix rain + telemetry on the lock screen
CL_SRC="$REPO_DIR/extensions/crimson-lock@sina"
CL_DIR="$HOME/.local/share/gnome-shell/extensions/crimson-lock@sina"
if [ -d "$CL_SRC" ]; then
    log "Installing Crimson Lock lock-screen extension..."
    run_cmd mkdir -p "$CL_DIR"
    run_cmd cp "$CL_SRC/metadata.json" "$CL_SRC/extension.js" "$CL_SRC/stylesheet.css" "$CL_DIR/"
    if [ "$DRY_RUN" -eq 0 ]; then
        # GNOME only rescans the extensions directory at startup, so enable it
        # through gsettings; it activates on the next login.
        CUR=$(gsettings get org.gnome.shell enabled-extensions)
        case "$CUR" in
            *crimson-lock@sina*) : ;;
            *)
                python3 - "$CUR" <<'PYEOF'
import ast, subprocess, sys
cur = sys.argv[1]
lst = ast.literal_eval(cur) if cur.strip().startswith('[') else []
lst.append('crimson-lock@sina')
subprocess.run(['gsettings', 'set', 'org.gnome.shell', 'enabled-extensions',
                '[' + ', '.join("'%s'" % x for x in lst) + ']'], check=True)
PYEOF
                ;;
        esac
    fi
fi

# Optional Zorin Dash floating dock styling
if [ "$DRY_RUN" -eq 0 ] && dconf list /org/gnome/shell/extensions/zorin-dash/ >/dev/null 2>&1; then
    log "Applying floating translucent dock settings to zorin-dash..."
    dconf load /org/gnome/shell/extensions/zorin-dash/ < "$REPO_DIR/dconf/dash.dconf" || true
fi

# 11. Optional GDM Login Screen & Zorin Mode fallback
if [ "$SKIP_GDM" -eq 0 ]; then
    if [ -f /etc/gdm3/greeter.dconf-defaults ]; then
        log "Configuring GDM login wallpaper..."
        run_cmd sudo cp "$REPO_DIR/wallpaper/wallpaper.png" /usr/share/backgrounds/crimson-matrix-login.png
        run_cmd sudo chmod 644 /usr/share/backgrounds/crimson-matrix-login.png
        if [ "$DRY_RUN" -eq 0 ]; then
            sudo mkdir -p /etc/dconf/db/gdm.d 2>/dev/null || true
            if grep -q "^\[org/gnome/desktop/background\]" /etc/gdm3/greeter.dconf-defaults; then
                sudo cp /etc/gdm3/greeter.dconf-defaults /etc/gdm3/greeter.dconf-defaults.cmg-bak 2>/dev/null || true
                sudo python3 - <<'PYEOF'
from pathlib import Path
p = Path("/etc/gdm3/greeter.dconf-defaults")
txt = p.read_text(encoding="utf-8")
block = (
    "\n[org/gnome/desktop/background]\n"
    "picture-uri='file:///usr/share/backgrounds/crimson-matrix-login.png'\n"
    "picture-uri-dark='file:///usr/share/backgrounds/crimson-matrix-login.png'\n"
    "picture-options='zoom'\n"
)
if "crimson-matrix-login.png" not in txt:
    txt = txt + block
    p.write_text(txt, encoding="utf-8")
PYEOF
            fi
            sudo dconf update || true
        fi
    fi

    # Zorin OS red fallback mode
    if [ -f /usr/share/gnome-shell/modes/zorin.json ] && [ -d /usr/share/gnome-shell/theme/ZorinRed-Dark ]; then
        log "Setting Zorin OS shell fallback theme to ZorinRed-Dark..."
        if [ "$DRY_RUN" -eq 0 ]; then
            sudo cp /usr/share/gnome-shell/modes/zorin.json /usr/share/gnome-shell/modes/zorin.json.cmg-bak 2>/dev/null || true
            sudo python3 - <<'PYEOF'
import json
from pathlib import Path
p = Path("/usr/share/gnome-shell/modes/zorin.json")
data = json.loads(p.read_text(encoding="utf-8"))
data["themeResourceName"] = "theme/ZorinRed-Dark/gnome-shell-theme.gresource"
p.write_text(json.dumps(data, indent=4) + "\n", encoding="utf-8")
PYEOF
        fi
    fi

    # Allow user-theme on unlock-dialog if system extension exists
    UT_META="/usr/share/gnome-shell/extensions/user-theme@gnome-shell-extensions.gcampax.github.com/metadata.json"
    if [ -f "$UT_META" ] && [ "$DRY_RUN" -eq 0 ]; then
        sudo python3 - <<PYEOF
import json
from pathlib import Path
p = Path("$UT_META")
data = json.loads(p.read_text(encoding="utf-8"))
modes = data.setdefault("session-modes", ["user"])
if "unlock-dialog" not in modes:
    modes.append("unlock-dialog")
    p.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
PYEOF
    fi
fi

# 12. Start Conky live immediately!
if [ "$DRY_RUN" -eq 0 ] && command -v conky >/dev/null 2>&1; then
    log "Launching Conky HUD & Matrix rain..."
    CONKY_SKIP_DELAY=1 nohup sh "$HOME/.conky/conky-startup.sh" >/dev/null 2>&1 &
fi

echo ""
log "Done! Log out and back in once for all GTK/Shell/GDM changes to fully settle."
if [ -d "$BACKUP_DIR" ]; then
    log "Previous configs backed up to: $BACKUP_DIR"
fi
echo ""
