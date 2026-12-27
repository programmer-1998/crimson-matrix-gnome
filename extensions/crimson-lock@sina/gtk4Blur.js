/* The GTK 4 stylesheet makes every GTK 4 window see-through, but Blur my Shell
 * only blurs the window classes on its whitelist. Add each GTK 4 app to that
 * list the first time one of its windows gets focus.
 */

import Gio from 'gi://Gio';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

function usesGtk4(window) {
    // Chromium also loads libgtk-4, but only GTK windows carry an application id.
    if (!window.gtk_application_id)
        return false;
    try {
        const [, maps] = Gio.File.new_for_path(`/proc/${window.get_pid()}/maps`).load_contents(null);
        return new TextDecoder().decode(maps).includes('/libgtk-4.so');
    } catch {
        return false; // the process has already exited
    }
}

export function blurIfGtk4(window) {
    const wmClass = window?.get_wm_class();
    const settings = Main.extensionManager.lookup('blur-my-shell@aunetx')?.stateObj
        ?.getSettings('org.gnome.shell.extensions.blur-my-shell.applications');
    if (!wmClass || !settings)
        return;
    const whitelist = settings.get_strv('whitelist');
    if (!whitelist.includes(wmClass) && usesGtk4(window))
        settings.set_strv('whitelist', [...whitelist, wmClass]);
}
