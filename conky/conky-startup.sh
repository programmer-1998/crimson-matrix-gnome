#!/bin/sh
# Crimson Matrix GNOME — Universal Conky Launcher
# Launches the Ruby-Red Matrix stream first so it stays beneath the 6 HUD widgets.

# Allow bypassing the initial login delay when testing manually:
#   CONKY_SKIP_DELAY=1 sh "$HOME/.conky/conky-startup.sh"
if [ "${CONKY_SKIP_DELAY:-0}" != "1" ]; then
    # Wait for a usable X/XWayland display rather than guessing with a fixed
    # sleep: conky's Cairo surface is nil until then, which left the Matrix
    # blank until the desktop was "nudged" (e.g. by switching workspace).
    i=0
    while [ $i -lt 60 ]; do
        xdpyinfo >/dev/null 2>&1 && break
        i=$((i + 1))
        sleep 0.5
    done
    # Let the shell finish mapping the desktop before placing override windows.
    sleep 8
fi

# Clean up this project's previous instances, and leave other Conky setups alone
pkill -u "$(id -u)" -f "^conky -c $HOME/(\.conky/widgets|\.config/conky/hacker_matrix)/" || true
sleep 0.5

# 1. Start background Matrix code rain first (anchors bottom of DESKTOP stack)
if [ -f "$HOME/.config/conky/hacker_matrix/conky.conf" ]; then
    (cd "$HOME/.config/conky/hacker_matrix" && nohup conky -c "$HOME/.config/conky/hacker_matrix/conky.conf" >/dev/null 2>&1 &)
    sleep 1.5
fi

# 2. Launch HUD widgets staggered on top.
#    1.2s apart: at 0.3s the windows raced each other for stacking order and
#    the Matrix occasionally ended up drawn over a widget.
WIDGET_DIR="$HOME/.conky/widgets"
for widget in clock_date.conkyrc weekday.conkyrc cpu4cores.conkyrc disk.conkyrc mem.conkyrc procs.conkyrc; do
    if [ -f "$WIDGET_DIR/$widget" ]; then
        (cd "$WIDGET_DIR" && nohup conky -c "$WIDGET_DIR/$widget" >/dev/null 2>&1 &)
        sleep 1.2
    fi
done
