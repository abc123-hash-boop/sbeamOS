#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

EXTENSION_UUID='dash-to-panel@jderose9.github.com'
EXTENSION_DIR="/usr/share/gnome-shell/extensions/${EXTENSION_UUID}"
SCHEMA_ID='org.gnome.shell.extensions.dash-to-panel'

for command in curl jq unzip gnome-shell glib-compile-schemas dconf; do
  command -v "$command" >/dev/null 2>&1 || die "$command is required to install Dash to Panel."
done

shell_version="$(gnome-shell --version | awk '{print $NF}' | cut -d. -f1)"
[[ "$shell_version" =~ ^[0-9]+$ ]] || die "Could not determine GNOME Shell version: $shell_version"

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

log "Finding Dash to Panel compatible with GNOME Shell ${shell_version}..."
curl --fail --location --show-error --silent --retry 3 "https://extensions.gnome.org/extension-info/?pk=1160&shell_version=${shell_version}" --output "$tmp_dir/extension-info.json"
download_path="$(jq -er --arg shell "$shell_version" '.shell_version_map[$shell].pk as $version | select($version != null) | .download_url' "$tmp_dir/extension-info.json")" || die "Dash to Panel does not publish a compatible release for GNOME Shell ${shell_version}."

log 'Downloading the compatible Dash to Panel extension...'
curl --fail --location --show-error --silent --retry 3 "https://extensions.gnome.org${download_path}" --output "$tmp_dir/dash-to-panel.zip"
unzip -q "$tmp_dir/dash-to-panel.zip" -d "$tmp_dir/extension"
[[ -f "$tmp_dir/extension/metadata.json" ]] || die 'Dash to Panel archive has no metadata.json.'
[[ "$(jq -r '.uuid' "$tmp_dir/extension/metadata.json")" == "$EXTENSION_UUID" ]] || die 'Downloaded extension UUID does not match Dash to Panel.'
jq -e --arg shell "$shell_version" '.["shell-version"] | index($shell) != null' "$tmp_dir/extension/metadata.json" >/dev/null || die "Downloaded Dash to Panel does not declare GNOME Shell ${shell_version} support."

schema_file="$tmp_dir/extension/schemas/${SCHEMA_ID}.gschema.xml"
[[ -s "$schema_file" ]] || die "Dash to Panel settings schema is missing: $schema_file"

log 'Installing Dash to Panel system-wide...'
rm -rf "$EXTENSION_DIR"
install -d -m 0755 "$EXTENSION_DIR"
cp -a "$tmp_dir/extension/." "$EXTENSION_DIR/"
# Make ZIP-extracted metadata readable by the unprivileged GNOME session.
chmod -R a+rX "$EXTENSION_DIR"
install -m 0644 "$schema_file" "/usr/share/glib-2.0/schemas/${SCHEMA_ID}.gschema.xml"
glib-compile-schemas /usr/share/glib-2.0/schemas

# Replace the compact Ubuntu Dock with a full-width Windows-style taskbar.
install -d -m 0755 /etc/dconf/db/local.d
cat > /etc/dconf/db/local.d/02-sbeamos-taskbar <<'DCONF'
[org/gnome/shell]
enabled-extensions=['dash-to-panel@jderose9.github.com', 'ding@rastersoft.com', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'arcmenu@arcmenu.com']

[org/gnome/shell/extensions/dash-to-panel]
panel-position='BOTTOM'
panel-size=44
intellihide=false
show-running-apps=true
show-favorites=true
show-window-previews=true
show-tooltip=true
multi-monitors=true
appicon-margin=6
appicon-padding=4
DCONF

dconf update
log "Dash to Panel $(jq -r '.version' "$EXTENSION_DIR/metadata.json") installed for GNOME Shell ${shell_version}; full-width bottom taskbar enabled."
