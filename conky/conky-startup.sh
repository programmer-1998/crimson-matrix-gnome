#!/bin/sh
# Crimson Matrix GNOME — Universal Conky Launcher
# Launches the Ruby-Red Matrix stream first so it stays beneath the 6 HUD widgets.

# Allow bypassing the initial login delay when testing manually:
#   CONKY_SKIP_DELAY=1 sh "$HOME/.conky/conky-startup.sh"
if [ "${CONKY_SKIP_DELAY:-0}" != "1" ]; then
    sleep 15
fi

# Clean up any previous instances cleanly
killall -q conky 2>/dev/null || true
sleep 0.5

# 1. Start background Matrix code rain first (anchors bottom of DESKTOP stack)
if [ -f "$HOME/.config/conky/hacker_matrix/conky.conf" ]; then
    (cd "$HOME/.config/conky/hacker_matrix" && nohup conky -c "$HOME/.config/conky/hacker_matrix/conky.conf" >/dev/null 2>&1 &)
    sleep 1.5
fi

# 2. Launch HUD widgets staggered on top
WIDGET_DIR="$HOME/.conky/widgets"
for widget in clock_date.conkyrc weekday.conkyrc cpu4cores.conkyrc disk.conkyrc mem.conkyrc procs.conkyrc; do
    if [ -f "$WIDGET_DIR/$widget" ]; then
        (cd "$WIDGET_DIR" && nohup conky -c "$WIDGET_DIR/$widget" >/dev/null 2>&1 &)
        sleep 0.3
    fi
done
