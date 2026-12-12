#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR=/usr/share/themes/SbeamOS
LIGHT_THEME_DIR=/usr/share/themes/SbeamOS-Light
THEME_SYNC_DIR=/usr/share/gnome-shell/extensions/sbeamos-theme-sync@sbeamos.org
ICON_THEME_NAME=SbeamOS-macOS
ICON_THEME_COMMIT=73d8040da51a9ed74e47c7366e7e9ff437601a5c

log "Installing the macOS-inspired SbeamOS full icon theme..."
ICON_TMP="$(mktemp -d)"
trap 'rm -rf -- "$ICON_TMP"' EXIT
curl --fail --location --silent --show-error --retry 3 \
  "https://codeload.github.com/vinceliuice/WhiteSur-icon-theme/tar.gz/${ICON_THEME_COMMIT}" \
  | tar -xz -C "$ICON_TMP" --strip-components=1
bash "$ICON_TMP/install.sh" --name "$ICON_THEME_NAME" --alternative
install -d -m 0755 /usr/share/doc/sbeamos/WhiteSur-icon-theme
install -m 0644 "$ICON_TMP/COPYING" /usr/share/doc/sbeamos/WhiteSur-icon-theme/COPYING
if [[ -f "$ICON_TMP/AUTHORS" ]]; then install -m 0644 "$ICON_TMP/AUTHORS" /usr/share/doc/sbeamos/WhiteSur-icon-theme/AUTHORS; fi
for variant in "$ICON_THEME_NAME" "$ICON_THEME_NAME-light" "$ICON_THEME_NAME-dark"; do
  icon_dir="/usr/share/icons/$variant"
  [[ -s "$icon_dir/index.theme" ]] || { log "ERROR: icon theme variant missing: $icon_dir"; exit 1; }
  # Keep a complete GNOME fallback for any app or symbolic icon not supplied upstream.
  sed -i 's/^Inherits=.*/Inherits=Adwaita,hicolor/' "$icon_dir/index.theme"
  gtk-update-icon-cache --force "$icon_dir"
done
rm -rf -- "$ICON_TMP"
trap - EXIT

log "Installing the original SbeamOS Nova GNOME theme..."
install -d -m 0755 "$THEME_DIR/gtk-3.0" "$THEME_DIR/gnome-shell"

cat > "$THEME_DIR/index.theme" <<'THEME'
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=SbeamOS
Comment=SbeamOS Nova — original graphite and arctic-cyan desktop theme
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=SbeamOS
MetacityTheme=SbeamOS
IconTheme=SbeamOS-macOS-dark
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


cat > /etc/gtk-3.0/settings.ini <<'GTK3SETTINGS'
[Settings]
gtk-theme-name=SbeamOS
# The GNOME session controls dark preference through color-scheme.
gtk-icon-theme-name=SbeamOS-macOS-dark
GTK3SETTINGS

# Provide a matching light GNOME Shell theme. The theme-sync extension selects
# it whenever GNOME's built-in Appearance setting changes to Light.
install -d -m 0755 "$LIGHT_THEME_DIR/gnome-shell" "$THEME_SYNC_DIR"
sed 's/^Name=SbeamOS$/Name=SbeamOS-Light/; s/graphite and arctic-cyan/light arctic-cyan/' \
  "$THEME_DIR/index.theme" > "$LIGHT_THEME_DIR/index.theme"
install -m 0644 "$SCRIPT_DIR/theme-sync/gnome-shell.css" \
  "$LIGHT_THEME_DIR/gnome-shell/gnome-shell.css"
install -m 0644 "$SCRIPT_DIR/theme-sync/extension.js" "$THEME_SYNC_DIR/extension.js"
shell_version="$(gnome-shell --version | awk '{print $NF}' | cut -d. -f1)"
[[ "$shell_version" =~ ^[0-9]+$ ]] || { printf '[ERROR] Cannot determine GNOME Shell version: %s\n' "$shell_version" >&2; exit 1; }
cat > "$THEME_SYNC_DIR/metadata.json" <<METADATA
{
  "uuid": "sbeamos-theme-sync@sbeamos.org",
  "name": "SbeamOS Theme Sync",
  "description": "Synchronizes SbeamOS light and dark desktop themes.",
  "shell-version": ["$shell_version"],
  "version": 1
}
METADATA
chmod -R a+rX "$LIGHT_THEME_DIR" "$THEME_SYNC_DIR"

log "SbeamOS Nova GTK3 light/dark variants, GNOME Shell themes and automatic theme sync installed."

# macOS-style traffic-light window controls. GTK keeps the native actions;
# only their appearance changes.
cat >> "$THEME_DIR/gtk-3.0/gtk.css" <<'GTK3CONTROLS'
/* macOS traffic-light window controls */
.titlebar button.titlebutton,
headerbar button.titlebutton {
  min-width: 12px;
  min-height: 12px;
  padding: 0;
  margin: 0 4px;
  border: 1px solid rgba(0,0,0,0.14);
  border-radius: 9999px;
  box-shadow: none;
}
.titlebar button.titlebutton image,
headerbar button.titlebutton image { opacity: 0; }
.titlebar button.titlebutton:hover image,
headerbar button.titlebutton:hover image { opacity: 1; }
.titlebar button.titlebutton.close,
headerbar button.titlebutton.close { background: #ff5f57; }
.titlebar button.titlebutton.minimize,
headerbar button.titlebutton.minimize { background: #febc2e; }
.titlebar button.titlebutton.maximize,
headerbar button.titlebutton.maximize { background: #28c840; }
.titlebar button.titlebutton.close:hover,
headerbar button.titlebutton.close:hover { background: #ff817a; }
.titlebar button.titlebutton.minimize:hover,
headerbar button.titlebutton.minimize:hover { background: #ffd05c; }
.titlebar button.titlebutton.maximize:hover,
headerbar button.titlebutton.maximize:hover { background: #55d66a; }
.titlebar button.titlebutton:backdrop,
headerbar button.titlebutton:backdrop { opacity: 0.62; }
GTK3CONTROLS
cat >> "$THEME_DIR/gtk-3.0/gtk-dark.css" <<'GTK3DARKCONTROLS'
/* macOS traffic-light window controls */
.titlebar button.titlebutton,
headerbar button.titlebutton {
  min-width: 12px;
  min-height: 12px;
  padding: 0;
  margin: 0 4px;
  border: 1px solid rgba(0,0,0,0.20);
  border-radius: 9999px;
  box-shadow: none;
}
.titlebar button.titlebutton image,
headerbar button.titlebutton image { opacity: 0; }
.titlebar button.titlebutton:hover image,
headerbar button.titlebutton:hover image { opacity: 1; }
.titlebar button.titlebutton.close,
headerbar button.titlebutton.close { background: #ff5f57; }
.titlebar button.titlebutton.minimize,
headerbar button.titlebutton.minimize { background: #febc2e; }
.titlebar button.titlebutton.maximize,
headerbar button.titlebutton.maximize { background: #28c840; }
.titlebar button.titlebutton.close:hover,
headerbar button.titlebutton.close:hover { background: #ff817a; }
.titlebar button.titlebutton.minimize:hover,
headerbar button.titlebutton.minimize:hover { background: #ffd05c; }
.titlebar button.titlebutton.maximize:hover,
headerbar button.titlebutton.maximize:hover { background: #55d66a; }
.titlebar button.titlebutton:backdrop,
headerbar button.titlebutton:backdrop { opacity: 0.62; }
GTK3DARKCONTROLS

# GTK 4/libadwaita reads the per-user stylesheet from the live user's home.
install -d -m 0755 /etc/skel/.config/gtk-4.0
cat > /etc/skel/.config/gtk-4.0/gtk.css <<'GTK4CONTROLS'
/* SbeamOS macOS traffic-light window controls for GTK 4/libadwaita. */
windowcontrols button {
  min-width: 12px;
  min-height: 12px;
  padding: 0;
  margin: 0 4px;
  border: 1px solid alpha(black, 0.16);
  border-radius: 9999px;
  box-shadow: none;
}
windowcontrols button image { opacity: 0; }
windowcontrols button:hover image { opacity: 1; }
windowcontrols button.close { background: #ff5f57; }
windowcontrols button.minimize { background: #febc2e; }
windowcontrols button.maximize { background: #28c840; }
windowcontrols button.close:hover { background: #ff817a; }
windowcontrols button.minimize:hover { background: #ffd05c; }
windowcontrols button.maximize:hover { background: #55d66a; }
GTK4CONTROLS
chmod 0644 /etc/skel/.config/gtk-4.0/gtk.css
