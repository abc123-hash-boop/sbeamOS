#!/usr/bin/env bash
set -Eeuo pipefail

log() { printf '[INFO] %s\n' "$*"; }

# Restore privileged helper modes explicitly. These mode bits are required by
# the live, unprivileged desktop session (notably sudo's set-user-ID bit).
setuid_root_files=(
  /usr/bin/sudo.ws
  /usr/bin/su
  /usr/bin/passwd
  /usr/bin/chfn
  /usr/bin/chsh
  /usr/bin/gpasswd
  /usr/bin/newgrp
  /usr/lib/polkit-1/polkit-agent-helper-1
  /usr/lib/openssh/ssh-keysign
)
for file in "${setuid_root_files[@]}"; do
  if [[ -f "$file" ]]; then
    chown root:root "$file"
    chmod 4755 "$file"
  fi
done

if [[ -f /usr/bin/crontab ]]; then
  chown root:crontab /usr/bin/crontab
  chmod 2755 /usr/bin/crontab
fi

if [[ -f /usr/lib/dbus-1.0/dbus-daemon-launch-helper ]]; then
  chown root:messagebus /usr/lib/dbus-1.0/dbus-daemon-launch-helper
  chmod 4754 /usr/lib/dbus-1.0/dbus-daemon-launch-helper
fi

log 'Restored setuid/setgid permissions for privileged system helpers.'
