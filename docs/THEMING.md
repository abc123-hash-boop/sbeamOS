# SbeamOS Nova desktop theme

SbeamOS Nova is the first-party GNOME visual identity: graphite surfaces, an arctic-cyan accent, and a Windows 11-inspired Win11 icon theme with Windows 11-style window controls.

## Design language

- **Identity:** quiet, technical, precise; graphite surfaces with an arctic-cyan accent.
- **Dark palette:** graphite window surfaces (`#182329`), deeper content surfaces (`#111a1f`), raised surfaces (`#223139`), cool text (`#e6eff1`), and cyan accent (`#55c7d0` / `#087f8c`).
- **Light palette:** cool mist background (`#f3f6f8`), white content surfaces, deep graphite text, and the same restrained cyan accent.
- **GTK 3:** native theme CSS for headers, buttons, entries, sidebars, selections, menus, progress controls, tooltips, and Windows 11-style titlebar controls.
- **GTK 4 / libadwaita:** per-user GTK 4 stylesheet applies matching Windows 11-style minimize, maximize, and close controls while retaining native window actions.
- **GNOME Shell:** dark graphite panel and menus, subtle cyan interaction states, and coordinated overview search and dock surfaces.
- **Icons:** the complete Win11 icon theme is installed as `SbeamOS-Win11`, with a `-dark` variant. This covers application, folder, device, file-type, preference, action, and symbolic status icons. Adwaita and hicolor remain fallbacks for uncovered icons.
- **Window controls:** close, minimize, and maximize remain native GNOME actions, placed on the right in Windows 11 order. Compact transparent buttons show the native action glyphs; hover adds a subtle surface, with a red close-button hover state.

## Icon theme provenance

The icon artwork is based on [Win11-icon-theme](https://github.com/yeyushengfan258/Win11-icon-theme), by yeyushengfan258, pinned to commit `a5b460a407da143b32f19a503d7fcebb3edf2371` for reproducible builds. It is distributed under GNU GPL version 3; the upstream `COPYING` license and `AUTHORS` attribution are installed under `/usr/share/doc/sbeamos/Win11-icon-theme/`. SbeamOS applies its own theme name and GNOME fallback chain. The theme is Windows 11-inspired and uses its own GPL-licensed artwork rather than bundling proprietary Microsoft assets.

## Source files

- `scripts/chroot/08-gnome-desktop.sh` installs the GTK icon-cache utility.
- `scripts/chroot/09-gnome-desktop-defaults.sh` selects the dark icon variant and configures the window-control order.
- `scripts/chroot/18-sbeamos-theme.sh` installs the pinned full icon theme, SbeamOS GTK/Shell assets, and GTK 3/4 Windows 11-style titlebar controls.
- `scripts/chroot/theme-sync/extension.js` switches the icon theme and GNOME Shell palette when the user changes between light and dark appearance.

GTK 4/libadwaita applications use their supported color-scheme preference and per-user stylesheet overrides; they are not treated as ordinary GTK 3 themes.

## Windows 11-style Start menu

SbeamOS uses the official ArcMenu GNOME Shell extension with its **11** layout. The layout provides a top search field, a pinned application grid, a recommended/frequent applications area, an All Apps view, and account/power controls. SbeamOS changes the frequent-applications heading to **Recommended**, applies the Nova graphite/cyan palette, and uses a four-pane Start glyph. Dash to Panel replaces the Ubuntu Dock with a full-width bottom taskbar. The Start launcher and pinned/running application icons are centered together; date and system indicators stay at the right.

- `scripts/chroot/20-arcmenu-start-menu.sh` selects the newest ArcMenu release supported by the target GNOME Shell version, installs it system-wide, and seeds its dconf defaults.
- The legacy `kiwimenu@kemma` extension is removed; ArcMenu is the enabled application menu.
