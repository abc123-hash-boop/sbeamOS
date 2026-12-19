#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BINARY="$SCRIPT_DIR/sbeamos-center"

log() { printf '[INFO] %s\n' "$*"; }

[[ -x "$BINARY" ]] || { printf '[ERROR] Prebuilt Sbeam Center binary missing: %s\n' "$BINARY" >&2; exit 1; }

log "Installing Sbeam Center runtime..."
apt-get install --yes --no-install-recommends libgtk-4-1

install -d -m 0755 /usr/lib/sbeamos /usr/share/applications \
  /usr/share/icons/hicolor/scalable/apps \
  /usr/share/icons/hicolor/512x512/apps
install -m 0755 "$BINARY" /usr/lib/sbeamos/sbeamos-center
install -m 0644 "$SCRIPT_DIR/org.sbeamos.Center.svg" /usr/share/icons/hicolor/scalable/apps/org.sbeamos.Center.svg
install -m 0644 "$SCRIPT_DIR/org.sbeamos.Center.png" /usr/share/icons/hicolor/512x512/apps/org.sbeamos.Center.png
gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true

cat > /usr/share/applications/org.sbeamos.Center.desktop <<'DESKTOP'
[Desktop Entry]
Version=1.0
Type=Application
Name=Sbeam Center
GenericName=System Control Center
Comment=Monitor and manage your SbeamOS desktop
Exec=/usr/lib/sbeamos/sbeamos-center
Icon=org.sbeamos.Center
Terminal=false
Categories=System;Settings;Monitor;
StartupNotify=true
DESKTOP

update-desktop-database /usr/share/applications 2>/dev/null || true
log "Sbeam Center installed."
