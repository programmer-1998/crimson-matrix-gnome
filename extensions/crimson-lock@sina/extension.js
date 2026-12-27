/* Crimson Lock — matrix rain + telemetry on the GNOME 46 lock screen.
 *
 * Conky cannot draw on the lock screen (it is a Clutter scene owned by
 * gnome-shell, not an X desktop window), so the same look is rebuilt here
 * with St/Clutter actors inside the unlock dialog's background group.
 */

import St from 'gi://St';
import GLib from 'gi://GLib';
import Clutter from 'gi://Clutter';
import GObject from 'gi://GObject';
import Pango from 'gi://Pango';
import Gio from 'gi://Gio';

import { InjectionManager } from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import { UnlockDialog } from 'resource:///org/gnome/shell/ui/unlockDialog.js';

import { blurIfGtk4 } from './gtk4Blur.js';

const SYMBOLS = ['0', '1', '</>', '#', '{}', '[]', '=>', '0x'];
const KEYWORDS = ['git', 'sudo', 'const', 'return', 'fn()', 'async', 'void'];

// Matches the desktop renderer: columns live in the left and right corridors
// only, so the wallpaper portrait in the middle stays clear.
const CORRIDOR = 0.11;      // fraction of width used per side
const COL_W = 34;           // px between columns
const ROW_H = 26;           // px between glyphs
const TICK_MS = 90;         // glyph advance rate

const RED = [
    'rgba(255,241,243,0.95)',
    'rgba(255,97,102,0.92)',
    'rgba(245,37,48,0.85)',
    'rgba(214,30,42,0.65)',
    'rgba(148,19,28,0.45)',
    'rgba(77,10,15,0.28)',
];

function pickToken() {
    return Math.random() < 0.66
        ? SYMBOLS[Math.floor(Math.random() * SYMBOLS.length)]
        : KEYWORDS[Math.floor(Math.random() * KEYWORDS.length)];
}

const MatrixColumn = GObject.registerClass(
class MatrixColumn extends St.Widget {
    _init(x, height) {
        super._init({
            x,
            y: 0,
            width: COL_W,
            height,
            layout_manager: new Clutter.BinLayout(),
        });
        this._rows = Math.max(3, Math.floor(height / ROW_H));
        this._labels = [];
        for (let i = 0; i < this._rows; i++) {
            const l = new St.Label({
                style_class: 'crimson-glyph',
                x: 0,
                y: i * ROW_H,
                text: '',
            });
            l.clutter_text.set_ellipsize(Pango.EllipsizeMode.NONE);
            this.add_child(l);
            this._labels.push(l);
        }
        this._head = -Math.floor(Math.random() * this._rows);
        this._len = 6 + Math.floor(Math.random() * 10);
        this._speedSkip = Math.floor(Math.random() * 3);
        this._frame = 0;
    }

    step() {
        this._frame++;
        if (this._speedSkip && this._frame % (this._speedSkip + 1) !== 0)
            return;

        this._head++;
        if (this._head - this._len > this._rows)
            this._head = -Math.floor(Math.random() * 8);

        for (let i = 0; i < this._rows; i++) {
            const d = this._head - i;
            const l = this._labels[i];
            if (d < 0 || d > this._len) {
                if (l.text !== '')
                    l.text = '';
                continue;
            }
            if (d === 0 || l.text === '')
                l.text = pickToken();
            const u = d / this._len;
            const idx = Math.min(RED.length - 1, Math.floor(u * RED.length));
            l.style = `color: ${RED[idx]};`;
        }
    }
});

export default class CrimsonLockExtension {
    enable() {
        this._timeout = null;
        this._statsTimeout = null;
        this._columns = [];
        this._container = null;
        this._widgetBox = null;

        // Show the wallpaper sharp: GNOME calls this after it builds the
        // lock-screen backgrounds, only to set up their blur.
        this._injections = new InjectionManager();
        this._injections.overrideMethod(UnlockDialog.prototype, '_updateBackgroundEffects',
            () => function () {
                for (const widget of this._backgroundGroup)
                    widget.remove_effect_by_name('blur');
            });

        this._focusId = global.display.connect('notify::focus-window',
            () => blurIfGtk4(global.display.focus_window));

        // The unlock dialog is constructed fresh on every lock and torn down
        // on unlock, so watch for it rather than assuming it exists: the
        // signal covers the common case, the 1s poll covers re-creation.
        const self = this;
        this._lockedId = Main.screenShield.connect('active-changed',
            () => self._sync());
        this._wallClockId = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT_IDLE, 1, () => {
            self._sync();
            return GLib.SOURCE_CONTINUE;
        });
        this._sync();
    }

    disable() {
        global.display.disconnect(this._focusId);
        this._injections.clear();
        this._injections = null;
        if (this._lockedId) {
            Main.screenShield.disconnect(this._lockedId);
            this._lockedId = null;
        }
        if (this._wallClockId) {
            GLib.source_remove(this._wallClockId);
            this._wallClockId = null;
        }
        this._teardown();
    }

    _activeDialog() {
        const dialog = Main.screenShield?._dialog;
        return dialog instanceof UnlockDialog ? dialog : null;
    }

    _sync() {
        const dialog = this._activeDialog();
        if (!dialog) {
            this._teardown();
            return;
        }
        // Rebuild if the dialog was recreated under us.
        if (this._container && this._container.get_parent() === null)
            this._teardown();
        if (!this._container)
            this._build();
    }

    _teardown() {
        if (this._timeout) {
            GLib.source_remove(this._timeout);
            this._timeout = null;
        }
        if (this._statsTimeout) {
            GLib.source_remove(this._statsTimeout);
            this._statsTimeout = null;
        }
        this._columns = [];
        if (this._container) {
            this._container.destroy();
            this._container = null;
        }
    }

    _build() {
        if (this._container)
            return;
        const dialog = this._activeDialog();
        if (!dialog || !dialog._backgroundGroup)
            return;

        const mon = Main.layoutManager.primaryMonitor;
        if (!mon)
            return;

        this._container = new St.Widget({
            style_class: 'crimson-lock-overlay',
            x: 0,
            y: 0,
            width: mon.width,
            height: mon.height,
            reactive: false,
            can_focus: false,
            track_hover: false,
        });

        // GNOME destroys everything in the background group when the monitors
        // change; stop the timers then, and let _sync build it again.
        this._container.connect('destroy', () => {
            this._container = null;
            this._teardown();
        });

        // Sit above the wallpaper but below the clock/password prompt.
        dialog._backgroundGroup.add_child(this._container);

        const side = Math.floor(mon.width * CORRIDOR);
        const addColumns = (startX, endX) => {
            for (let x = startX; x < endX - COL_W; x += COL_W) {
                const c = new MatrixColumn(x, mon.height);
                this._container.add_child(c);
                this._columns.push(c);
            }
        };
        addColumns(6, side);
        addColumns(mon.width - side, mon.width - 6);

        this._buildWidgets(mon);

        this._timeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT_IDLE, TICK_MS, () => {
            for (const c of this._columns)
                c.step();
            return GLib.SOURCE_CONTINUE;
        });
    }

    _buildWidgets(mon) {
        // Bottom telemetry strip, mirroring the desktop Conky row at y≈850/1080.
        const box = new St.BoxLayout({
            style_class: 'crimson-lock-stats',
            x: Math.floor(mon.width * 0.115),
            y: Math.floor(mon.height * 0.787),
            width: Math.floor(mon.width * 0.52),
            vertical: false,
        });

        this._stats = [];
        const mk = (label) => {
            const col = new St.BoxLayout({
                vertical: true,
                style_class: 'crimson-stat',
            });
            const cap = new St.Label({
                style_class: 'crimson-stat-cap',
                text: label,
            });
            const val = new St.Label({
                style_class: 'crimson-stat-val',
                text: '--',
            });
            col.add_child(cap);
            col.add_child(val);
            box.add_child(col);
            this._stats.push(val);
            return val;
        };

        this._cpuVal = mk('CPU');
        this._memVal = mk('RAM');
        this._diskVal = mk('ROOT');
        this._upVal = mk('UPTIME');

        this._container.add_child(box);
        this._widgetBox = box;

        this._prevCpu = null;
        this._refreshStats();
        this._statsTimeout = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT_IDLE, 2, () => {
            this._refreshStats();
            return GLib.SOURCE_CONTINUE;
        });
    }

    _readFile(path) {
        try {
            const [ok, bytes] = GLib.file_get_contents(path);
            if (!ok)
                return null;
            return new TextDecoder().decode(bytes);
        } catch (e) {
            return null;
        }
    }

    _refreshStats() {
        // CPU: delta of /proc/stat jiffies between samples.
        const stat = this._readFile('/proc/stat');
        if (stat) {
            const f = stat.split('\n')[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = f[3] + (f[4] || 0);
            const total = f.reduce((a, b) => a + b, 0);
            if (this._prevCpu) {
                const dt = total - this._prevCpu.total;
                const di = idle - this._prevCpu.idle;
                if (dt > 0) {
                    const pct = Math.max(0, Math.min(100, Math.round(100 * (1 - di / dt))));
                    this._cpuVal.text = `${pct}%`;
                }
            }
            this._prevCpu = { idle, total };
        }

        const mem = this._readFile('/proc/meminfo');
        if (mem) {
            const get = (k) => {
                const m = mem.match(new RegExp(`^${k}:\\s+(\\d+)`, 'm'));
                return m ? parseInt(m[1], 10) : 0;
            };
            const totalKb = get('MemTotal');
            const availKb = get('MemAvailable');
            if (totalKb > 0) {
                const pct = Math.round(100 * (1 - availKb / totalKb));
                this._memVal.text = `${pct}%`;
            }
        }

        try {
            const fileRoot = Gio.File.new_for_path('/');
            const info = fileRoot.query_filesystem_info('filesystem::size,filesystem::used', null);
            const size = info.get_attribute_uint64('filesystem::size');
            const used = info.get_attribute_uint64('filesystem::used');
            if (size > 0)
                this._diskVal.text = `${Math.round(100 * used / size)}%`;
        } catch (e) {
            // Non-fatal: leave the placeholder.
        }

        const up = this._readFile('/proc/uptime');
        if (up) {
            const secs = parseFloat(up.split(' ')[0]);
            const h = Math.floor(secs / 3600);
            const m = Math.floor((secs % 3600) / 60);
            this._upVal.text = h > 0 ? `${h}h ${m}m` : `${m}m`;
        }
    }
}
