#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

EXTENSION_UUID='arcmenu@arcmenu.com'
EXTENSION_DIR="/usr/share/gnome-shell/extensions/${EXTENSION_UUID}"
SCHEMA_ID='org.gnome.shell.extensions.arcmenu'

command -v curl >/dev/null 2>&1 || die 'curl is required to download ArcMenu.'
command -v jq >/dev/null 2>&1 || die 'jq is required to select the compatible ArcMenu release.'
command -v unzip >/dev/null 2>&1 || die 'unzip is required to install ArcMenu.'

# ArcMenu's Eleven layout reads the freedesktop application tree. Minimal GNOME
# installations may omit the menu definition, causing ArcMenu to fail at runtime.
log 'Installing GNOME application menu definitions required by ArcMenu...'
apt-get install -y --no-install-recommends gnome-menus

install -d -m 0755 /etc/xdg/menus
# Ubuntu names the menu gnome-applications.menu; ArcMenu looks up the
# freedesktop-standard applications.menu name through GMenu.Tree.
ln -sfn gnome-applications.menu /etc/xdg/menus/applications.menu
[[ -r /etc/xdg/menus/applications.menu ]] \
  || die 'ArcMenu application menu definition is missing.'


shell_version="$(gnome-shell --version | sed -E 's/.* ([0-9]+)(\..*)?$/\1/')"
[[ "$shell_version" =~ ^[0-9]+$ ]] || die "Could not determine GNOME Shell version: $shell_version"

log "Finding the latest ArcMenu release compatible with GNOME Shell ${shell_version}..."
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

curl --fail --location --show-error --silent --retry 3 \
  "https://extensions.gnome.org/extension-info/?pk=3628&shell_version=${shell_version}" \
  --output "$tmp_dir/extension-info.json"

version_tag="$(jq -er --arg shell "$shell_version" '.shell_version_map[$shell].pk' "$tmp_dir/extension-info.json")" \
  || die "ArcMenu does not publish a compatible release for GNOME Shell ${shell_version}."
download_path="$(jq -er '.download_url' "$tmp_dir/extension-info.json")"

log "Downloading ArcMenu release tag ${version_tag}..."
curl --fail --location --show-error --silent --retry 3 \
  "https://extensions.gnome.org${download_path}" \
  --output "$tmp_dir/arcmenu.zip"
unzip -q "$tmp_dir/arcmenu.zip" -d "$tmp_dir/extension"

[[ -f "$tmp_dir/extension/metadata.json" ]] || die 'ArcMenu archive does not contain metadata.json.'
[[ "$(jq -r '.uuid' "$tmp_dir/extension/metadata.json")" == "$EXTENSION_UUID" ]] \
  || die 'Downloaded GNOME extension UUID does not match ArcMenu.'
jq -e --arg shell "$shell_version" '.["shell-version"] | index($shell) != null' \
  "$tmp_dir/extension/metadata.json" >/dev/null \
  || die "Downloaded ArcMenu release does not declare GNOME Shell ${shell_version} support."

log 'Installing ArcMenu system-wide...'
rm -rf "$EXTENSION_DIR"
install -d -m 0755 "$EXTENSION_DIR"
cp -a "$tmp_dir/extension/." "$EXTENSION_DIR/"
# Make ZIP-extracted metadata readable by the unprivileged GNOME session.
chmod -R a+rX "$EXTENSION_DIR"

# Install the settings schema into the system schema directory so dconf can
# compile the factory defaults for the live user created from /etc/skel.
schema_file="$EXTENSION_DIR/schemas/${SCHEMA_ID}.gschema.xml"
[[ -s "$schema_file" ]] || die "ArcMenu settings schema is missing: $schema_file"
install -m 0644 "$schema_file" "/usr/share/glib-2.0/schemas/${SCHEMA_ID}.gschema.xml"
# GNOME Shell loads extension settings from the extension-local schema cache.
# Installing only the global copy leaves ArcMenu enabled in dconf but unable
# to initialize at runtime (missing schemas/gschemas.compiled).
glib-compile-schemas "$EXTENSION_DIR/schemas"
[[ -s "$EXTENSION_DIR/schemas/gschemas.compiled" ]] \
  || die 'ArcMenu local compiled schema cache was not generated.'

# The stock Eleven layout already provides a search field, pinned app grid,
# frequent-applications section, All Apps navigation, account and power row.
# Rename Frequent to Recommended to match Windows 11's Start terminology.
sed -i "s/createLabelRow(_('Frequent'))/createLabelRow(_('Recommended'))/" \
  "$EXTENSION_DIR/menulayouts/eleven.js"

# A refined SbeamOS Start glyph: balanced four-pane geometry, soft corners,
# a restrained cyan-to-blue finish, and a subtle highlight that stays crisp at 24px.
install -d -m 0755 /usr/share/icons
cat > /usr/share/icons/sbeamos-start.svg <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <defs>
    <linearGradient id="sbeam" x1="2" y1="2" x2="22" y2="22" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#8BE9F0"/>
      <stop offset="0.52" stop-color="#55C7D0"/>
      <stop offset="1" stop-color="#398FE8"/>
    </linearGradient>
  </defs>
  <g fill="url(#sbeam)" stroke="#E8FCFF" stroke-opacity=".22" stroke-width=".35">
    <rect x="2.1" y="2.1" width="8.75" height="8.75" rx="1.45"/>
    <rect x="13.15" y="2.1" width="8.75" height="8.75" rx="1.45"/>
    <rect x="2.1" y="13.15" width="8.75" height="8.75" rx="1.45"/>
    <rect x="13.15" y="13.15" width="8.75" height="8.75" rx="1.45"/>
  </g>
</svg>
SVG

# Seed the system dconf database with the SbeamOS Windows 11-style Start menu.
install -d -m 0755 /etc/dconf/db/local.d
cat > /etc/dconf/db/local.d/01-sbeamos-arcmenu <<'DCONF'
[org/gnome/shell]
enabled-extensions=['ding@rastersoft.com', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'arcmenu@arcmenu.com', 'sbeamos-theme-sync@sbeamos.org']

[org/gnome/shell/extensions/arcmenu]
menu-layout='11'
override-menu-theme=true
menu-background-color='rgba(24,35,41,0.98)'
menu-foreground-color='rgb(230,239,241)'
menu-border-color='rgba(85,199,208,0.32)'
menu-border-width=1
menu-border-radius=18
menu-font-size=11
menu-separator-color='rgba(220,240,243,0.12)'
menu-item-hover-bg-color='rgba(85,199,208,0.18)'
menu-item-hover-fg-color='rgb(230,239,241)'
menu-item-active-bg-color='rgb(8,127,140)'
menu-item-active-fg-color='rgb(255,255,255)'
menu-button-appearance='Icon'
menu-button-left-click-action='ArcMenu'
menu-button-icon='/usr/share/icons/sbeamos-start.svg'
menu-button-icon-size=24
menu-position-alignment=50
# Anchor the Eleven Start menu to the monitor's bottom-center, not to the
# ArcMenu button's position on the taskbar. This keeps it centered on screen.
force-menu-location='BottomCentered'
position-in-panel='Center'
eleven-show-frequent-apps=true
show-user-avatar=true
searchbar-default-top-location='Top'
pinned-apps=[{'id': 'google-chrome.desktop'}, {'id': 'org.sbeamos.Store.desktop'}, {'id': 'org.gnome.Nautilus.desktop'}, {'id': 'org.gnome.Ptyxis.desktop'}, {'id': 'org.gnome.Settings.desktop'}, {'id': 'org.gnome.Calculator.desktop'}, {'id': 'org.gnome.TextEditor.desktop'}, {'id': 'org.gnome.Loupe.desktop'}]
eleven-layout-extra-shortcuts=[{'id': 'org.gnome.Nautilus.desktop'}, {'id': 'org.gnome.Ptyxis.desktop'}, {'id': 'org.gnome.Settings.desktop'}]
DCONF

# Retire the former Apple-style menu extension if it is still present.
rm -rf /usr/share/gnome-shell/extensions/kiwimenu@kemma

log 'Compiling dconf defaults with ArcMenu enabled...'
glib-compile-schemas /usr/share/glib-2.0/schemas
dconf update

log "ArcMenu $(jq -r '.["version-name"] // .version' "$EXTENSION_DIR/metadata.json") installed."
log 'SbeamOS Start menu configured with the ArcMenu Eleven layout and Nova colors.'
