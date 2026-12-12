import Gio from 'gi://Gio';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

export default class SbeamOSThemeSync extends Extension {
    enable() {
        this._interface = new Gio.Settings({schema_id: 'org.gnome.desktop.interface'});
        this._sync = () => {
            const dark = this._interface.get_string('color-scheme') !== 'prefer-light';
            this._interface.set_string('icon-theme', dark ? 'SbeamOS-macOS-dark' : 'SbeamOS-macOS-light');
            try {
                const shell = new Gio.Settings({schema_id: 'org.gnome.shell.extensions.user-theme'});
                shell.set_string('name', dark ? 'SbeamOS' : 'SbeamOS-Light');
            } catch (error) {
                console.error(`SbeamOS theme: could not switch GNOME Shell theme: ${error}`);
            }
            try {
                const arc = new Gio.Settings({schema_id: 'org.gnome.shell.extensions.arcmenu'});
                const values = dark ? {
                    'menu-background-color': 'rgba(24,35,41,0.98)',
                    'menu-foreground-color': 'rgb(230,239,241)',
                    'menu-border-color': 'rgba(85,199,208,0.32)',
                    'menu-separator-color': 'rgba(220,240,243,0.12)',
                    'menu-item-hover-bg-color': 'rgba(85,199,208,0.18)',
                    'menu-item-hover-fg-color': 'rgb(230,239,241)',
                    'menu-item-active-bg-color': 'rgb(8,127,140)',
                    'menu-item-active-fg-color': 'rgb(255,255,255)',
                } : {
                    'menu-background-color': 'rgba(255,255,255,0.98)',
                    'menu-foreground-color': 'rgb(23,37,45)',
                    'menu-border-color': 'rgba(23,37,45,0.14)',
                    'menu-separator-color': 'rgba(23,37,45,0.10)',
                    'menu-item-hover-bg-color': 'rgba(8,127,140,0.10)',
                    'menu-item-hover-fg-color': 'rgb(7,92,101)',
                    'menu-item-active-bg-color': 'rgb(8,127,140)',
                    'menu-item-active-fg-color': 'rgb(255,255,255)',
                };
                for (const [key, value] of Object.entries(values))
                    arc.set_string(key, value);
            } catch (error) {
                console.error(`SbeamOS theme: could not switch ArcMenu palette: ${error}`);
            }
            try {
                const panel = new Gio.Settings({schema_id: 'org.gnome.shell.extensions.dash-to-panel'});
                panel.set_string('trans-bg-color', dark ? '#182329' : '#f8fafb');
            } catch (error) {
                console.error(`SbeamOS theme: could not switch taskbar palette: ${error}`);
            }
        };
        this._sync();
        this._signal = this._interface.connect('changed::color-scheme', this._sync);
    }

    disable() {
        if (this._signal && this._interface)
            this._interface.disconnect(this._signal);
        this._signal = null;
        this._sync = null;
        this._interface = null;
    }
}
