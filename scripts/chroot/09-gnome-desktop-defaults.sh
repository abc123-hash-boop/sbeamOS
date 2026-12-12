#!/usr/bin/env bash
set -Eeuo pipefail

log() {
  printf '[INFO] %s\n' "$*"
}


# Configure the SbeamOS GNOME desktop defaults and extension set.
# Enable DING, the SbeamOS shell theme, and ArcMenu; remove the legacy Kiwimenu extension.
install -d -m 0755 /etc/dconf/profile /etc/dconf/db/local.d

cat > /etc/dconf/profile/user <<'EOF'
user-db:user
system-db:local
EOF

cat > /etc/dconf/db/local.d/00-sbeamos-desktop <<'EOF'
[org/gnome/shell]
enabled-extensions=['ding@rastersoft.com', 'user-theme@gnome-shell-extensions.gcampax.github.com', 'arcmenu@arcmenu.com', 'sbeamos-theme-sync@sbeamos.org']

[org/gnome/shell/extensions/ding]
show-home=true
show-trash=true
show-volumes=true

[org/gnome/desktop/input-sources]
sources=[('xkb', 'us')]
current=0

[org/gnome/desktop/wm/preferences]
button-layout=':minimize,maximize,close'

[org/gnome/desktop/interface]
gtk-theme='SbeamOS'
icon-theme='SbeamOS-Win11-dark'
color-scheme='prefer-dark'

[org/gnome/shell/extensions/user-theme]
name='SbeamOS'

[org/gnome/desktop/background]
picture-uri='file:///usr/share/backgrounds/sbeamos/WP12-LM.png'
picture-uri-dark='file:///usr/share/backgrounds/sbeamos/WP12-DM.png'
picture-options='zoom'
color-shading-type='solid'
primary-color='#101827'
secondary-color='#101827'
EOF

log "Removing obsolete SbeamOS theme assets and extensions..."
rm -rf /usr/share/themes/SbeamOS /usr/share/icons/SbeamOS \
  /usr/share/themes/SbeamOS-Light-blue /usr/share/themes/SbeamOS-Light-blue-hdpi \
  /usr/share/themes/SbeamOS-Light-blue-xhdpi \
  /usr/share/icons/SbeamOS-blue /usr/share/icons/SbeamOS-blue-dark \
  /usr/share/icons/SbeamOS-blue-light \
  /usr/share/gnome-shell/extensions/kiwimenu@kemma \
  /usr/share/gnome-shell/extensions/blur-my-shell@aunetx
log "Compiling the system dconf database..."
dconf update

log "SbeamOS theme, DING and US keyboard configured."
