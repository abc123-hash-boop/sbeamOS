# SbeamOS Nova GNOME theme

SbeamOS Nova is the first-party GNOME visual identity. It is an original theme maintained in this repository, not a recolor or download of a third-party theme.

## Design language

- **Identity:** quiet, technical, precise; graphite surfaces with an arctic-cyan accent.
- **Dark palette:** graphite window surfaces (`#182329`), deeper content surfaces (`#111a1f`), raised surfaces (`#223139`), cool text (`#e6eff1`), and cyan accent (`#55c7d0` / `#087f8c`).
- **Light palette:** cool mist background (`#f3f6f8`), white content surfaces, deep graphite text, and the same restrained cyan accent.
- **GTK 3:** native theme CSS for headers, buttons, entries, sidebars, selections, menus, progress controls, and tooltips, with light and dark variants.
- **GTK 4 / libadwaita:** user stylesheet overrides the system color tokens and selected surfaces while retaining native widget behavior.
- **GNOME Shell:** dark graphite panel and menus, subtle cyan interaction states, and coordinated overview search and dock surfaces.
- **Icons:** retain the complete Adwaita icon set for application coverage and visual consistency.

## Source files

- `scripts/chroot/18-sbeamos-theme.sh` installs the original theme assets.
- `scripts/chroot/09-gnome-desktop-defaults.sh` selects SbeamOS, enables its GNOME Shell theme extension, and sets the initial dark appearance.

GTK 4/libadwaita applications use their supported color-scheme preference and per-user stylesheet overrides; they are not treated as ordinary GTK 3 themes.

## Windows 11-style Start menu

SbeamOS uses the official ArcMenu GNOME Shell extension with its **11** layout. The layout provides a top search field, a pinned application grid, a recommended/frequent applications area, an All Apps view, and account/power controls. SbeamOS changes the frequent-applications heading to **Recommended**, applies the Nova graphite/cyan palette, and uses a four-pane Start glyph. Dash to Panel replaces the Ubuntu Dock with a full-width bottom taskbar. The Start launcher and pinned/running application icons are centered together; date and system indicators stay at the right. date and system indicators stay at the right.

- `scripts/chroot/20-arcmenu-start-menu.sh` selects the newest ArcMenu release supported by the target GNOME Shell version, installs it system-wide, and seeds its dconf defaults.
- The legacy `kiwimenu@kemma` extension is removed; ArcMenu is the enabled application menu.
