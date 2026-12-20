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
apt-get install --yes --no-install-recommends "$WORK_DIR/$STORE_DEB"

log "Configuring the system-wide Flathub remote..."
flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak remotes --system --columns=name,url | grep -q '^flathub[[:space:]]' \
  || die "The Flathub system remote was not registered successfully."

log "Sbeam Store and system-wide Flatpak support installed."
