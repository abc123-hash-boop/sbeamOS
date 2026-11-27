#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }
THEME_DIR=/usr/share/themes/SbeamOS
GTK4_DIR=/etc/skel/.config/gtk-4.0

log "Installing the original SbeamOS Nova GNOME theme..."
install -d -m 0755 "$THEME_DIR/gtk-3.0" "$THEME_DIR/gnome-shell" "$GTK4_DIR"

cat > "$THEME_DIR/index.theme" <<'THEME'
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=SbeamOS
Comment=SbeamOS Nova — original graphite and arctic-cyan desktop theme
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=SbeamOS
MetacityTheme=SbeamOS
IconTheme=Adwaita
CursorTheme=Adwaita
ButtonLayout=close,minimize,maximize:
THEME

cat > "$THEME_DIR/gtk-3.0/gtk.css" <<'GTK3'
/* SbeamOS Nova — light surfaces */
@define-color accent_color #087f8c;
@define-color accent_bg_color #087f8c;
@define-color accent_fg_color #ffffff;
@define-color window_bg_color #f3f6f8;
@define-color window_fg_color #17252d;
@define-color view_bg_color #ffffff;
@define-color view_fg_color #17252d;
@define-color headerbar_bg_color #f8fafb;
@define-color headerbar_fg_color #17252d;
@define-color card_bg_color #ffffff;
@define-color popover_bg_color #ffffff;
@define-color popover_fg_color #17252d;
@define-color sidebar_bg_color #eaf0f2;
@define-color borders rgba(23,37,45,0.13);
@define-color theme_selected_bg_color #087f8c;
@define-color theme_selected_fg_color #ffffff;

* { -GtkWidget-focus-line-width: 0; -GtkWidget-focus-padding: 2; outline-color: alpha(#12a6b2,0.45); }
window, .background { background-color: #f3f6f8; color: #17252d; }
headerbar, .titlebar { min-height: 42px; padding: 5px 10px; color: #17252d; background: #f8fafb; border: 0; border-bottom: 1px solid rgba(23,37,45,0.12); box-shadow: none; }
headerbar button, button { color: #263941; background: #ffffff; border: 1px solid rgba(23,37,45,0.15); border-radius: 8px; padding: 6px 11px; box-shadow: none; }
button:hover { background: #e8f4f4; border-color: rgba(8,127,140,0.42); }
button:active, button:checked { color: #075c65; background: #d8eeee; border-color: #087f8c; }
button:disabled { color: #8b999e; background: #edf1f2; }
entry, spinbutton { color: #17252d; background: #ffffff; border: 1px solid rgba(23,37,45,0.19); border-radius: 8px; padding: 7px 10px; }
entry:focus, spinbutton:focus { border-color: #087f8c; box-shadow: 0 0 0 2px alpha(#12a6b2,0.18); }
textview, list, row, treeview.view, .view { color: #17252d; background: #ffffff; }
.sidebar, placessidebar, .navigation-sidebar { color: #344950; background: #eaf0f2; }
.sidebar row, placessidebar row { min-height: 34px; border-radius: 7px; margin: 2px 6px; }
.sidebar row:selected, placessidebar row:selected, row:selected { color: #075c65; background: #d8eeee; }
progressbar progress, scale highlight { background: #087f8c; border-radius: 99px; }
progressbar trough, scale trough { background: #dce5e7; border-radius: 99px; }
scrollbar slider { background: alpha(#40565d,0.34); border-radius: 99px; min-width: 6px; min-height: 6px; }
tooltip { color: #f4fbfc; background: #17252d; border: 1px solid alpha(#ffffff,0.12); border-radius: 7px; padding: 5px 8px; }
popover, menu { color: #17252d; background: #ffffff; border: 1px solid rgba(23,37,45,0.13); border-radius: 10px; box-shadow: 0 8px 26px rgba(14,32,38,0.13); }
GTK3

cat > "$THEME_DIR/gtk-3.0/gtk-dark.css" <<'GTK3DARK'
/* SbeamOS Nova — dark surfaces */
@define-color accent_color #55c7d0;
@define-color accent_bg_color #087f8c;
@define-color accent_fg_color #ffffff;
@define-color window_bg_color #182329;
@define-color window_fg_color #e6eff1;
@define-color view_bg_color #111a1f;
@define-color view_fg_color #e6eff1;
@define-color headerbar_bg_color #202e35;
@define-color headerbar_fg_color #edf5f6;
@define-color card_bg_color #223139;
@define-color popover_bg_color #223139;
@define-color popover_fg_color #edf5f6;
@define-color sidebar_bg_color #1c2a31;
@define-color borders rgba(220,240,243,0.12);
@define-color theme_selected_bg_color #087f8c;
@define-color theme_selected_fg_color #ffffff;
* { -GtkWidget-focus-line-width: 0; -GtkWidget-focus-padding: 2; outline-color: alpha(#55c7d0,0.5); }
window, .background { background-color: #182329; color: #e6eff1; }
headerbar, .titlebar { min-height: 42px; padding: 5px 10px; color: #edf5f6; background: #202e35; border: 0; border-bottom: 1px solid rgba(220,240,243,0.11); box-shadow: none; }
headerbar button, button { color: #e3edef; background: #293a42; border: 1px solid rgba(220,240,243,0.13); border-radius: 8px; padding: 6px 11px; box-shadow: none; }
button:hover { background: #344b54; border-color: rgba(85,199,208,0.48); }
button:active, button:checked { color: #b9f4f3; background: #174c53; border-color: #329da5; }
button:disabled { color: #788b91; background: #202d33; }
entry, spinbutton { color: #e6eff1; background: #111a1f; border: 1px solid rgba(220,240,243,0.17); border-radius: 8px; padding: 7px 10px; }
entry:focus, spinbutton:focus { border-color: #55c7d0; box-shadow: 0 0 0 2px alpha(#55c7d0,0.18); }
textview, list, row, treeview.view, .view { color: #e6eff1; background: #111a1f; }
.sidebar, placessidebar, .navigation-sidebar { color: #c5d6da; background: #1c2a31; }
.sidebar row, placessidebar row { min-height: 34px; border-radius: 7px; margin: 2px 6px; }
.sidebar row:selected, placessidebar row:selected, row:selected { color: #b9f4f3; background: #174c53; }
progressbar progress, scale highlight { background: #55c7d0; border-radius: 99px; }
progressbar trough, scale trough { background: #34464e; border-radius: 99px; }
scrollbar slider { background: alpha(#c5d6da,0.32); border-radius: 99px; min-width: 6px; min-height: 6px; }
tooltip { color: #edf5f6; background: #0d1519; border: 1px solid alpha(#ffffff,0.12); border-radius: 7px; padding: 5px 8px; }
popover, menu { color: #edf5f6; background: #223139; border: 1px solid rgba(220,240,243,0.13); border-radius: 10px; box-shadow: 0 8px 26px rgba(0,0,0,0.25); }
GTK3DARK

cat > "$THEME_DIR/gnome-shell/gnome-shell.css" <<'SHELL'
/* SbeamOS Nova — GNOME Shell */
stage { font-family: Cantarell, sans-serif; color: #e6eff1; }
#panel { background-color: rgba(17,26,31,0.94); color: #e6eff1; border-bottom: 1px solid rgba(85,199,208,0.20); font-weight: 600; }
#panel .panel-button { color: #e6eff1; border-radius: 7px; margin: 3px 2px; padding: 0 9px; }
#panel .panel-button:hover, #panel .panel-button:active, #panel .panel-button:checked { color: #b9f4f3; background-color: rgba(85,199,208,0.17); }
.popup-menu-content { padding: 7px; border: 1px solid rgba(85,199,208,0.20); border-radius: 12px; background-color: #223139; color: #e6eff1; box-shadow: 0 12px 32px rgba(0,0,0,0.30); }
.popup-menu-item { color: #e6eff1; border-radius: 7px; padding: 8px 12px; }
.popup-menu-item:hover, .popup-menu-item:focus { color: #b9f4f3; background-color: rgba(85,199,208,0.17); }
.popup-separator-menu-item .popup-separator { background-color: rgba(220,240,243,0.13); }
.calendar, .datemenu-calendar-column { color: #e6eff1; }
.calendar .calendar-day { border-radius: 7px; }
.calendar .calendar-day:selected { color: #ffffff; background-color: #087f8c; }
#dash { padding: 7px 10px; background-color: rgba(28,42,49,0.92); border: 1px solid rgba(85,199,208,0.20); border-radius: 15px; }
.search-entry { color: #e6eff1; background-color: #223139; border: 1px solid rgba(85,199,208,0.35); border-radius: 10px; }
SHELL

cat > "$GTK4_DIR/gtk.css" <<'GTK4'
/* SbeamOS Nova — GTK 4 / libadwaita user stylesheet overrides.
 * Libadwaita applications retain their native widget behavior and accessibility.
 */
:root {
  --accent-bg-color: #087f8c;
  --accent-fg-color: #ffffff;
  --accent-color: #55c7d0;
  --window-bg-color: #182329;
  --window-fg-color: #e6eff1;
  --view-bg-color: #111a1f;
  --view-fg-color: #e6eff1;
  --headerbar-bg-color: #202e35;
  --headerbar-fg-color: #edf5f6;
  --card-bg-color: #223139;
  --popover-bg-color: #223139;
  --popover-fg-color: #edf5f6;
  --sidebar-bg-color: #1c2a31;
  --sidebar-fg-color: #c5d6da;
  --borders: rgba(220,240,243,0.12);
}

window, .background { background-color: #182329; color: #e6eff1; }
headerbar { background-color: #202e35; box-shadow: 0 1px 0 rgba(220,240,243,0.10); }
button.suggested-action, button.pill:checked { background-color: #087f8c; color: #ffffff; }
.navigation-sidebar row:selected { background-color: #174c53; color: #b9f4f3; }
card, .card { border: 1px solid rgba(220,240,243,0.10); border-radius: 12px; box-shadow: 0 2px 9px rgba(0,0,0,0.15); }

@media (prefers-color-scheme: light) {
  :root {
    --accent-bg-color: #087f8c;
    --accent-fg-color: #ffffff;
    --accent-color: #087f8c;
    --window-bg-color: #f3f6f8;
    --window-fg-color: #17252d;
    --view-bg-color: #ffffff;
    --view-fg-color: #17252d;
    --headerbar-bg-color: #f8fafb;
    --headerbar-fg-color: #17252d;
    --card-bg-color: #ffffff;
    --popover-bg-color: #ffffff;
    --popover-fg-color: #17252d;
    --sidebar-bg-color: #eaf0f2;
    --sidebar-fg-color: #344950;
    --borders: rgba(23,37,45,0.13);
  }
  window, .background { background-color: #f3f6f8; color: #17252d; }
  headerbar { background-color: #f8fafb; box-shadow: 0 1px 0 rgba(23,37,45,0.10); }
  button.suggested-action, button.pill:checked { background-color: #087f8c; color: #ffffff; }
  .navigation-sidebar row:selected { background-color: #d8eeee; color: #075c65; }
  card, .card { border: 1px solid rgba(23,37,45,0.10); box-shadow: 0 2px 9px rgba(14,32,38,0.06); }
}
GTK4

cat > /etc/gtk-3.0/settings.ini <<'GTK3SETTINGS'
[Settings]
gtk-theme-name=SbeamOS
gtk-application-prefer-dark-theme=true
gtk-icon-theme-name=Adwaita
GTK3SETTINGS

log "SbeamOS Nova GTK3, GTK4/libadwaita and GNOME Shell styles installed."
