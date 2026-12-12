# SbeamOS Nova desktop theme

SbeamOS Nova is the first-party GNOME visual identity: graphite surfaces, an arctic-cyan accent, and a macOS-inspired icon and window-control treatment.

## Design language

- **Identity:** quiet, technical, precise; graphite surfaces with an arctic-cyan accent.
- **Dark palette:** graphite window surfaces (`#182329`), deeper content surfaces (`#111a1f`), raised surfaces (`#223139`), cool text (`#e6eff1`), and cyan accent (`#55c7d0` / `#087f8c`).
- **Light palette:** cool mist background (`#f3f6f8`), white content surfaces, deep graphite text, and the same restrained cyan accent.
- **GTK 3:** native theme CSS for headers, buttons, entries, sidebars, selections, menus, progress controls, tooltips, and macOS-style traffic-light window controls.
- **GTK 4 / libadwaita:** per-user GTK 4 stylesheet applies matching red close, yellow minimize, and green maximize controls while retaining native window actions.
- **GNOME Shell:** dark graphite panel and menus, subtle cyan interaction states, and coordinated overview search and dock surfaces.
- **Icons:** the complete WhiteSur icon theme is installed as `SbeamOS-macOS`, with `-light` and `-dark` variants. This covers application, folder, device, file-type, preference, action, and symbolic status icons. Adwaita and hicolor remain fallbacks for uncovered icons.
- **Window controls:** close, minimize, and maximize remain native GNOME actions, placed on the left in macOS order and styled as red, yellow, and green circles. Hover reveals the native action glyph.

## Icon theme provenance

The icon artwork is based on [WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme), by vinceliuice, pinned to commit `73d8040da51a9ed74e47c7366e7e9ff437601a5c` for reproducible builds. It is distributed under GNU GPL version 3; the upstream `COPYING` license and `AUTHORS` attribution are installed under `/usr/share/doc/sbeamos/WhiteSur-icon-theme/`. SbeamOS applies its own theme name and GNOME fallback chain. The theme is macOS-inspired and does not include Apple's proprietary system assets.

## Source files

- `scripts/chroot/08-gnome-desktop.sh` installs the GTK icon-cache utility.
- `scripts/chroot/09-gnome-desktop-defaults.sh` selects the dark icon variant and configures the window-control order.
- `scripts/chroot/18-sbeamos-theme.sh` installs the pinned full icon theme, SbeamOS GTK/Shell assets, and GTK 3/4 traffic-light controls.
- `scripts/chroot/theme-sync/extension.js` switches the icon theme and GNOME Shell palette when the user changes between light and dark appearance.

GTK 4/libadwaita applications use their supported color-scheme preference and per-user stylesheet overrides; they are not treated as ordinary GTK 3 themes.

## Windows 11-style Start menu

SbeamOS uses the official ArcMenu GNOME Shell extension with its **11** layout. The layout provides a top search field, a pinned application grid, a recommended/frequent applications area, an All Apps view, and account/power controls. SbeamOS changes the frequent-applications heading to **Recommended**, applies the Nova graphite/cyan palette, and uses a four-pane Start glyph. Dash to Panel replaces the Ubuntu Dock with a full-width bottom taskbar. The Start launcher and pinned/running application icons are centered together; date and system indicators stay at the right.

- `scripts/chroot/20-arcmenu-start-menu.sh` selects the newest ArcMenu release supported by the target GNOME Shell version, installs it system-wide, and seeds its dconf defaults.
- The legacy `kiwimenu@kemma` extension is removed; ArcMenu is the enabled application menu.
