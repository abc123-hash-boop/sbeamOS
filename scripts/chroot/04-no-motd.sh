#!/usr/bin/env bash
set -Eeuo pipefail

log() {
  printf '[INFO] %s\n' "$*"
}

log "Removing Ubuntu update-manager and stock dynamic MOTD snippets..."

rm -rf -- /etc/update-manager/ /etc/update-motd.d/

log "MOTD cleanup completed."
