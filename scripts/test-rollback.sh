#!/usr/bin/env bash
# Installs twice into a throwaway home, uninstalls, and checks that every file and
# setting is back as it was. Touches nothing outside the throwaway directory.
# Needs dconf-cli, dbus-daemon and the packages install.sh uses.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ "${1:-}" != "--inside" ]; then
    T="$(mktemp -d)"
    mkdir -p "$T/home" "$T/bin" "$T/run"
    chmod 700 "$T/run"
    # These would reach the real session, so replace them. conky must not start either.
    for cmd in systemctl gnome-extensions sudo conky; do
        printf '#!/bin/sh\nexit 0\n' > "$T/bin/$cmd"
    done
    cat > "$T/bin/flatpak" <<'STUB'
#!/bin/sh
case "$*" in
    list*) printf 'org.demo.Kde\torg.kde.Platform/x86_64/6\norg.demo.X11\torg.kde.Platform/x86_64/6\n' ;;
    *show-permissions\ org.demo.Kde) echo 'sockets=fallback-x11;wayland;' ;;
    *show-permissions*) echo 'sockets=x11;' ;;
    *nosocket*org.demo.Kde) printf '[Context]\nsockets=!wayland;\n' > "$HOME/.local/share/flatpak/overrides/org.demo.Kde" ;;
    *nosocket*) echo "unexpected: $*" >&2; exit 1 ;;
    override*filesystem*) sed -i 's#^filesystems=.*#filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;~/.themes:ro;xdg-music;#' "$HOME/.local/share/flatpak/overrides/global" ;;
esac
STUB
    chmod +x "$T/bin"/*
    echo "Working in $T"
    exec env -i PATH="$T/bin:/usr/bin:/bin" HOME="$T/home" XDG_RUNTIME_DIR="$T/run" LANG=C.UTF-8 \
        dbus-run-session -- "$REPO_DIR/scripts/test-rollback.sh" --inside 2>&1
fi

# The user's own things, under the same names the installer uses
cd "$HOME"
mkdir -p .themes/Colloid-Red-Dark .conky/widgets .config/conky/hacker_matrix .config/gtk-3.0 .config/gtk-4.0 \
    .config/autostart .local/share/flatpak/overrides .local/share/gnome-shell/extensions
echo mine > .themes/Colloid-Red-Dark/my-edit.css
echo mine > .conky/widgets/clock_date.conkyrc
echo mine > .conky/widgets/unrelated.conkyrc
echo mine > .conky/conky-startup.sh
echo mine > .config/conky/hacker_matrix/conky.conf
echo mine > .config/gtk-3.0/gtk.css
echo mine > .config/autostart/conky.desktop
ln -s /nonexistent .config/gtk-4.0/gtk.css
printf '[Context]\nfilesystems=xdg-music;\n' > .local/share/flatpak/overrides/global
dconf write /org/gnome/desktop/interface/gtk-theme "'MyTheme'"
dconf write /org/gnome/shell/extensions/blur-my-shell/brightness 0.5

snapshot() {
    find . -mindepth 1 \( -path ./.cache -o -path './.local/state' -o -path ./.config/dconf -o -name org.demo.Kde \) -prune \
        -o ! -type d -printf '%P %l ' -exec sh -c '[ -L "$1" ] || md5sum < "$1"; echo' _ {} \; | sort
    dconf dump /
}
snapshot > "$HOME/../before"

"$REPO_DIR/install.sh" --skip-packages --skip-gdm > "$HOME/../install.log"
"$REPO_DIR/install.sh" --skip-packages --skip-gdm >> "$HOME/../install.log"
[ -f .conky/widgets/lua/cores.lua ]
[ ! -e .themes/Colloid-Red-Dark/my-edit.css ]
[ "$(dconf read /org/gnome/desktop/interface/gtk-theme)" = "'Colloid-Red-Dark'" ]
grep -q '!wayland' .local/share/flatpak/overrides/org.demo.Kde

# One process that looks like ours, one that belongs to another Conky setup
bash -c 'exec -a conky sh -c "$HOME/.conky/widgets/none 2>/dev/null; sleep 60; :"' > /dev/null 2>&1 & ours=$!
bash -c 'exec -a conky sh -c "$HOME/other/none 2>/dev/null; sleep 60; :"' > /dev/null 2>&1 & other=$!
sleep 1
"$REPO_DIR/uninstall.sh" > "$HOME/../uninstall.log"
if kill -0 "$ours" 2>/dev/null; then echo "FAIL: our Conky is still running"; exit 1; fi
kill -0 "$other" || { echo "FAIL: another Conky setup was stopped"; exit 1; }
kill "$other"

if grep -q '!wayland' .local/share/flatpak/overrides/org.demo.Kde; then echo "FAIL: Flatpak override left"; exit 1; fi
snapshot > "$HOME/../after"
diff "$HOME/../before" "$HOME/../after" && echo "PASS: everything is back as it was"
