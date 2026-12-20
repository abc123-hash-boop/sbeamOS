#!/usr/bin/env bash
set -Eeuo pipefail

export DEBIAN_FRONTEND=noninteractive

log() { printf '[INFO] %s\n' "$*"; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

STORE_VERSION="0.1.0"
STORE_DEB="sbeam-store_${STORE_VERSION}-1_amd64.deb"
STORE_URL="https://github.com/abc123-hash-boop/store/releases/download/v${STORE_VERSION}/${STORE_DEB}"
STORE_SHA256="99aeee21f0f94611e73795d6bc900e8ca81c846e21b9d6685a05468ab5d7980d"

[[ "$(dpkg --print-architecture)" == "amd64" ]] \
  || die "Sbeam Store ${STORE_VERSION} currently has an amd64 package; this image architecture is $(dpkg --print-architecture)."

WORK_DIR="$(mktemp -d /tmp/sbeam-store.XXXXXX)"
trap 'rm -rf "$WORK_DIR"' EXIT

log "Downloading Sbeam Store ${STORE_VERSION} Debian package..."
curl --fail --location --retry 3 --retry-delay 2 \
  "$STORE_URL" --output "$WORK_DIR/$STORE_DEB"
printf '%s  %s\n' "$STORE_SHA256" "$WORK_DIR/$STORE_DEB" | sha256sum --check --status \
  || die "Sbeam Store package checksum verification failed."

log "Installing Sbeam Store and its runtime dependencies (including Flatpak and PolicyKit)..."
# Do not let the package post-install hook connect to the build host's system
# D-Bus socket, which is visible through the chroot /run bind mount. The hook
# may warn that Flathub setup was deferred; a first-boot unit configures it on
# the actual SbeamOS system bus.
DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/sbeamos-no-system-bus \
  apt-get install --yes --no-install-recommends "$WORK_DIR/$STORE_DEB"

log "Installing the first-boot system-wide Flathub setup unit..."
install -D -m 0644 "$(dirname "$0")/systemd/sbeamos-flathub-setup.service" \
  /etc/systemd/system/sbeamos-flathub-setup.service
systemctl enable sbeamos-flathub-setup.service

log "Sbeam Store and Flatpak installed; Flathub will be registered on first boot."
