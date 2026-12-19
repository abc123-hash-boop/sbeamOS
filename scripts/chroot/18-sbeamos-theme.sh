#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR=/usr/share/themes/SbeamOS
LIGHT_THEME_DIR=/usr/share/themes/SbeamOS-Light
THEME_SYNC_DIR=/usr/share/gnome-shell/extensions/sbeamos-theme-sync@sbeamos.org
ICON_THEME_NAME=SbeamOS-Win11
ICON_THEME_COMMIT=a5b460a407da143b32f19a503d7fcebb3edf2371

log "Installing the Windows 11-inspired SbeamOS full icon theme..."
ICON_TMP="$(mktemp -d)"
trap 'rm -rf -- "$ICON_TMP"' EXIT
curl --fail --location --silent --show-error --retry 3 "https://codeload.github.com/yeyushengfan258/Win11-icon-theme/tar.gz/${ICON_THEME_COMMIT}" | tar -xz -C "$ICON_TMP" --strip-components=1
bash "$ICON_TMP/install.sh" --dest /usr/share/icons --name "$ICON_THEME_NAME" --theme default
install -d -m 0755 /usr/share/doc/sbeamos/Win11-icon-theme
install -m 0644 "$ICON_TMP/COPYING" /usr/share/doc/sbeamos/Win11-icon-theme/COPYING
if [[ -f "$ICON_TMP/AUTHORS" ]]; then install -m 0644 "$ICON_TMP/AUTHORS" /usr/share/doc/sbeamos/Win11-icon-theme/AUTHORS; fi
for variant in "$ICON_THEME_NAME" "$ICON_THEME_NAME-dark"; do
  icon_dir="/usr/share/icons/$variant"
  [[ -s "$icon_dir/index.theme" ]] || { log "ERROR: icon theme variant missing: $icon_dir"; exit 1; }
  sed -i "s/^Name=.*/Name=${variant}/; s/^Inherits=.*/Inherits=Adwaita,hicolor/" "$icon_dir/index.theme"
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
IconTheme=SbeamOS-Win11-dark
CursorTheme=Adwaita
ButtonLayout=:minimize,maximize,close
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
gtk-icon-theme-name=SbeamOS-Win11-dark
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

# Windows 11-style titlebar controls. Keep GTK's native window actions;
# use compact neutral buttons with familiar minimize, maximize and close glyphs.
cat >> "$THEME_DIR/gtk-3.0/gtk.css" <<'GTK3CONTROLS'
.titlebar button.titlebutton,
headerbar button.titlebutton {
  min-width: 44px;
  min-height: 32px;
  padding: 0;
  margin: 0;
  border: 0;
  border-radius: 0;
  background: transparent;
  color: #263941;
  box-shadow: none;
}
.titlebar button.titlebutton image,
headerbar button.titlebutton image { opacity: 1; }
.titlebar button.titlebutton:hover,
headerbar button.titlebutton:hover { background: #e5e9eb; }
.titlebar button.titlebutton.close:hover,
headerbar button.titlebutton.close:hover { background: #c42b1c; color: #ffffff; }
.titlebar button.titlebutton:backdrop,
headerbar button.titlebutton:backdrop { background: transparent; }
GTK3CONTROLS
cat >> "$THEME_DIR/gtk-3.0/gtk-dark.css" <<'GTK3DARKCONTROLS'
.titlebar button.titlebutton,
headerbar button.titlebutton {
  min-width: 44px;
  min-height: 32px;
  padding: 0;
  margin: 0;
  border: 0;
  border-radius: 0;
  background: transparent;
  color: #e3edef;
  box-shadow: none;
}
.titlebar button.titlebutton image,
headerbar button.titlebutton image { opacity: 1; }
.titlebar button.titlebutton:hover,
headerbar button.titlebutton:hover { background: #3a464c; }
.titlebar button.titlebutton.close:hover,
headerbar button.titlebutton.close:hover { background: #c42b1c; color: #ffffff; }
.titlebar button.titlebutton:backdrop,
headerbar button.titlebutton:backdrop { background: transparent; }
GTK3DARKCONTROLS

# GTK 4/libadwaita titlebar controls use the same Windows 11 treatment.
install -d -m 0755 /etc/skel/.config/gtk-4.0
cat > /etc/skel/.config/gtk-4.0/gtk.css <<'GTK4CONTROLS'
windowcontrols button {
  min-width: 44px;
  min-height: 32px;
  padding: 0;
  margin: 0;
  border: 0;
  border-radius: 0;
  background: transparent;
  color: inherit;
  box-shadow: none;
}
windowcontrols button image { opacity: 1; }
windowcontrols button:hover { background: alpha(currentColor, 0.10); }
windowcontrols button.close:hover { background: #c42b1c; color: #ffffff; }
GTK4CONTROLS
chmod 0644 /etc/skel/.config/gtk-4.0/gtk.css

# SbeamOS status glyphs: compact Windows 11-inspired Wi-Fi and battery icons.
# Symbolic SVGs use currentColor so they remain legible in both shell palettes.
for variant in "$ICON_THEME_NAME" "$ICON_THEME_NAME-dark"; do
  status_dir="/usr/share/icons/$variant/scalable/status"
  install -d -m 0755 "$status_dir"
  for level in none weak ok good excellent; do
    case "$level" in
      none) arcs='' ;;
      weak) arcs='<path d="M5.2 9.2a4.1 4.1 0 0 1 5.6 0"/>' ;;
      ok) arcs='<path d="M3.3 7.4a7 7 0 0 1 9.4 0M5.2 9.2a4.1 4.1 0 0 1 5.6 0"/>' ;;
      good) arcs='<path d="M1.5 5.5a9.7 9.7 0 0 1 13 0M3.3 7.4a7 7 0 0 1 9.4 0M5.2 9.2a4.1 4.1 0 0 1 5.6 0"/>' ;;
      excellent) arcs='<path d="M1.5 5.5a9.7 9.7 0 0 1 13 0M3.3 7.4a7 7 0 0 1 9.4 0M5.2 9.2a4.1 4.1 0 0 1 5.6 0"/>' ;;
    esac
    dot=''
    [[ "$level" == none ]] || dot='<circle cx="8" cy="12.2" r="1" fill="currentColor" stroke="none"/>'
    cat > "$status_dir/network-wireless-signal-${level}-symbolic.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><g fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round">$arcs</g>$dot</svg>
SVG
  done
  cat > "$status_dir/network-wired-symbolic.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><g fill="none" stroke="currentColor" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round"><rect x="2.2" y="2.2" width="11.6" height="7.1" rx="1.8"/><path d="M5.2 9.3v2.1h5.6V9.3M8 11.4v2.4M5.5 5.7h.1m2.4 0h.1m2.4 0h.1"/></g></svg>
SVG
  for percent in 0 10 20 30 40 50 60 70 80 90 100; do
    fill=$((percent * 8 / 100))
    cat > "$status_dir/battery-level-${percent}-symbolic.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><g fill="none" stroke="currentColor" stroke-width="1.25" stroke-linejoin="round"><rect x="1.4" y="4" width="12" height="8" rx="1.7"/><path d="M13.4 6.3h1.2v3.4h-1.2"/></g><rect x="3" y="5.6" width="$fill" height="4.8" rx=".65" fill="currentColor"/></svg>
SVG
  done
  for icon in battery-full-charged-symbolic battery-good-charging-symbolic battery-caution-symbolic battery-low-symbolic; do
    case "$icon" in
      battery-full-charged-symbolic) level=100 ;;
      battery-good-charging-symbolic) level=70 ;;
      battery-caution-symbolic) level=20 ;;
      battery-low-symbolic) level=10 ;;
    esac
    cat > "$status_dir/$icon.svg" <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><g fill="none" stroke="currentColor" stroke-width="1.25" stroke-linejoin="round"><rect x="1.4" y="4" width="12" height="8" rx="1.7"/><path d="M13.4 6.3h1.2v3.4h-1.2"/></g><rect x="3" y="5.6" width="$((level * 8 / 100))" height="4.8" rx=".65" fill="currentColor"/></svg>
SVG
  done
  gtk-update-icon-cache --force "/usr/share/icons/$variant"
done
