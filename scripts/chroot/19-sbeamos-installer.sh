#!/usr/bin/env bash
set -Eeuo pipefail

export DEBIAN_FRONTEND=noninteractive
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SOURCE="$SCRIPT_DIR/calamares"

log() { printf '[INFO] %s\n' "$*"; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

[[ -s "$CONFIG_SOURCE/settings.conf" ]] || die "Calamares settings are missing: $CONFIG_SOURCE/settings.conf"
[[ -s "$CONFIG_SOURCE/modules/unpackfs.conf" ]] || die "Calamares unpackfs configuration is missing."

log "Installing Calamares and SbeamOS installer dependencies..."
apt-get install --yes --no-install-recommends \
  calamares \
  qml6-module-qtquick \
  zenity \
  squashfs-tools \
  rsync \
  parted \
  dosfstools \
  e2fsprogs \
  btrfs-progs \
  lvm2 \
  cryptsetup \
  os-prober \
  grub2-common \
  grub-pc-bin \
  grub-efi-amd64-bin \
  efibootmgr

log "Installing SbeamOS Calamares configuration..."
install -d -m 0755 \
  /etc/calamares/modules \
  /etc/calamares/branding/sbeamos \
  /usr/share/applications \
  /etc/skel/Desktop

install -m 0644 "$CONFIG_SOURCE/settings.conf" /etc/calamares/settings.conf
cp -a "$CONFIG_SOURCE/modules/." /etc/calamares/modules/
cp -a "$CONFIG_SOURCE/branding/." /etc/calamares/branding/sbeamos/

release_version="$(< "$SCRIPT_DIR/VERSION")"
sed -i "s/^  version: .*/  version: $release_version/; s/^  shortVersion: .*/  shortVersion: $release_version/; s/^  versionedName: .*/  versionedName: SbeamOS $release_version/; s/^  shortVersionedName: .*/  shortVersionedName: SbeamOS $release_version/" \
  /etc/calamares/branding/sbeamos/branding.desc

log "Installing the SbeamOS installer launcher..."
install -m 0755 "$CONFIG_SOURCE/sbeamos-installer" /usr/bin/sbeamos-installer
install -m 0644 "$CONFIG_SOURCE/sbeamos-installer.desktop" \
  /usr/share/applications/sbeamos-installer.desktop
install -m 0755 "$CONFIG_SOURCE/sbeamos-installer.desktop" \
  "/etc/skel/Desktop/Install SbeamOS.desktop"

log "Calamares and SbeamOS installer configuration installed."
