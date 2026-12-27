# shellcheck shell=bash
# Sourced by install.sh and uninstall.sh. Before the first install changes anything,
# save_originals keeps the user's own files and settings; restore_originals puts them back.

STATE="$HOME/.local/state/crimson-matrix"

# Everything install.sh writes, relative to $HOME.
OWNED=(
    Pictures/crimson-matrix-wallpaper.png
    .local/share/fonts/crimson-matrix
    .themes/Colloid-Red-Dark
    .local/share/icons/Glass-Squircle-Red
    .icons/Layan-white-cursors
    .config/gtk-3.0/gtk.css
    .config/gtk-3.0/macos-controls
    .config/gtk-3.0/macos-window-controls.css
    .config/gtk-4.0/gtk.css
    .config/gtk-4.0/gtk-dark.css
    .config/gtk-4.0/macos-controls
    .config/gtk-4.0/macos-window-controls.css
    .config/environment.d/60-crimson-qt.conf
    .config/conky/hacker_matrix
    .conky/conky-startup.sh
    .conky/widgets/clock_date.conkyrc
    .conky/widgets/weekday.conkyrc
    .conky/widgets/cpu4cores.conkyrc
    .conky/widgets/disk.conkyrc
    .conky/widgets/mem.conkyrc
    .conky/widgets/procs.conkyrc
    .conky/widgets/lua/cores.lua
    .config/autostart/conky.desktop
    .config/systemd/user/crimson-guard.service
    .local/share/crimson-matrix
    .local/share/gnome-shell/extensions/crimson-lock@sina
)

# Every dconf key install.sh sets. A path ending in "/" is kept as a whole directory.
SETTINGS=(
    /org/gnome/desktop/interface/gtk-theme
    /org/gnome/desktop/interface/icon-theme
    /org/gnome/desktop/interface/cursor-theme
    /org/gnome/desktop/interface/color-scheme
    /org/gnome/desktop/interface/font-name
    /org/gnome/desktop/interface/monospace-font-name
    /org/gnome/desktop/background/picture-uri
    /org/gnome/desktop/background/picture-uri-dark
    /org/gnome/desktop/background/picture-options
    /org/gnome/desktop/screensaver/picture-uri
    /org/gnome/shell/extensions/user-theme/name
    /org/gnome/shell/extensions/blur-my-shell/
    /org/gnome/shell/extensions/zorin-dash/
)

# Installers before this file existed left timestamped backups, and the oldest one
# holds the user's own files. Themes already replaced by them cannot be recovered.
adopt_old_install() {
    local oldest
    oldest="$(find "$HOME/.config" -maxdepth 1 -name 'crimson-matrix-backup-*' | sort | head -n 1)"
    [ -n "$oldest" ] || return 0
    cp -a "$oldest/." "$STATE/original/"
    printf '%s\n' "${OWNED[@]}" > "$STATE/manifest"
}

save_originals() {
    local path key file
    mkdir -p "$STATE/original" "$STATE/dconf"
    if [ ! -e "$STATE/manifest" ]; then
        touch "$STATE/manifest"
        adopt_old_install
    fi
    for path in "${OWNED[@]}"; do
        grep -qxF "$path" "$STATE/manifest" && continue
        if [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ]; then
            mkdir -p "$STATE/original/$(dirname "$path")"
            cp -a "$HOME/$path" "$STATE/original/$path"
        fi
        # Writing through a link would change the file it points to
        if [ -L "$HOME/$path" ]; then rm "$HOME/$path"; fi
        echo "$path" >> "$STATE/manifest"   # only after the copy succeeded
    done
    for key in "${SETTINGS[@]}"; do
        file="$STATE/dconf/${key//\//,}"
        [ -e "$file" ] && continue
        case "$key" in
            */) dconf dump "$key" > "$file" ;;
            *) dconf read "$key" > "$file" ;;
        esac
    done
}

restore_originals() {
    local path key file
    while read -r path; do
        rm -rf "${HOME:?}/${path:?}"
        if [ -e "$STATE/original/$path" ] || [ -L "$STATE/original/$path" ]; then
            mkdir -p "$(dirname "$HOME/$path")"
            cp -a "$STATE/original/$path" "$HOME/$path"
        fi
    done < "$STATE/manifest"
    for key in "${SETTINGS[@]}"; do
        file="$STATE/dconf/${key//\//,}"
        [ -e "$file" ] || continue
        case "$key" in
            */) dconf reset -f "$key"; dconf load "$key" < "$file" ;;
            *) if [ -s "$file" ]; then dconf write "$key" "$(cat "$file")"; else dconf reset "$key"; fi ;;
        esac
    done
}

# Only this project's Conky windows, not other Conky setups of the same user.
stop_conky() {
    pkill -u "$(id -u)" -f "^conky -c $HOME/(\.conky/widgets|\.config/conky/hacker_matrix)/" || true
}
