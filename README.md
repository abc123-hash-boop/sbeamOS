# SbeamOS

SbeamOS alpha-9 is an Ubuntu 26.04 (Resolute)-based Linux desktop distribution project.
The SbeamOS release identifier is maintained in the root `VERSION` file; the
current release candidate is alpha-9.
The current build targets amd64 PCs and uses GNOME, systemd, Dracut, SquashFS,
OverlayFS and GRUB for its Live environment. Casper is not part of the Live
boot design.

The graphical system installer is Calamares. SbeamOS provides its own
configuration and branding while using Calamares modules for partitioning,
mounting, SquashFS deployment, user creation, initramfs generation and GRUB
installation. The previous GTK installer source remains in `installer/` as a
reference implementation, but is no longer installed in the Live image.

## Desktop appearance

SbeamOS uses its own Aurora visual system: a crisp light surface palette, deep slate typography, a blue accent, custom GTK 3 and GTK 4/libadwaita styling, a matching GNOME Shell theme, and a complete Windows 11-inspired icon theme with light/dark variants and Windows 11-style window controls. GNOME Tweaks and Extension Manager remain available for user customization. Dash to Panel replaces Ubuntu Dock with a persistent, full-width bottom taskbar: ArcMenu Start and pinned/running app icons centered together, with date and system indicators at right.

The visual style is implemented with GNOME Shell extensions and GTK themes; it does not replace GNOME with KDE or bundle proprietary Microsoft system assets. See [docs/THEMING.md](docs/THEMING.md) for components, pinned source revisions and license details.

SbeamOS core desktop applications follow the [Rust + GTK 4 technology standard](docs/TECHNOLOGY.md).

## Sbeam Center

SbeamOS includes **Sbeam Center**, its unified system dashboard. It provides live CPU, memory, root filesystem and (when exposed by the graphics driver) GPU utilization, with two-second refreshes. Quick actions open GNOME Settings, System Monitor, Disks and the terminal. The app is pinned to the default taskbar and is a native **Rust + GTK 4** application. It reuses GNOME system utilities rather than replacing their mature settings interfaces. Rust + GTK 4 is the official technology standard for SbeamOS core desktop applications.

## SSH and login banner

SbeamOS replaces the minimal/stock login message with a branded dynamic MOTD. It displays the release name, hostname, kernel, uptime, CPU, memory, root filesystem usage, IPv4 addresses and load average. The banner uses ANSI color when the terminal supports it and requires no additional runtime utility beyond the base system.

## Build stages

Run the scripts from the repository root; they resolve their own paths, so the
current working directory does not need to be the project directory.

```bash
./download.sh
./chroot.sh
sudo ./build-iso.sh
```

`download.sh` creates the Ubuntu RootFS with debootstrap. `chroot.sh` installs
and configures the SbeamOS system, kernel, GNOME desktop, Google Chrome Stable,
everyday desktop applications, Sbeam Center, Calamares and the dedicated Dracut Live initramfs.
`build-iso.sh` creates a SquashFS root image and invokes GRUB to produce a
hybrid BIOS/UEFI ISO.

## Installer architecture

- Calamares is launched from the GNOME Live session through the Live-session privilege wrapper.
- The installer deploys the same `LiveOS/rootfs.squashfs` image that was booted.
- Calamares' partition module provides automatic and manual partitioning.
- The selected disk layout is mounted and populated by the `unpackfs` module.
- The target initramfs is regenerated with Calamares' Dracut module.
- GRUB is installed for the firmware mode used to boot the Live ISO.
- Calamares and its launcher are removed from the installed target before
  unmounting, so the installed desktop does not retain the Live installer.

The old GTK installer is retained as source code only. It is not the active
installation path.

The Calamares integration is in its first stage and has not yet passed the
full QEMU BIOS/UEFI installation matrix. Do not use it on disks containing
data you need to keep. Encryption and dual-boot scenarios must be tested
separately before being treated as supported.

## Included desktop applications

- **Web:** Google Chrome Stable (official Google DEB and APT repository).
- **Office:** LibreOffice Writer, Calc and Impress.
- **PDF:** Papers.
- **Video and music:** Showtime and Rhythmbox.
- **Files and screenshots:** File Roller and GNOME Screenshot.
- **Scanning and credentials:** Document Scanner (Simple Scan) and Seahorse.
- **Calendar:** GNOME Calendar.
- **Downloads:** Transmission GTK.
- **Existing GNOME utilities:** Calculator, Text Editor, Loupe, Disks and
  System Monitor.
- **System dashboard:** Sbeam Center with live CPU, memory, storage and
  available GPU metrics plus quick access to system tools.

- **Software management:** Sbeam Store, preinstalled and pinned to the taskbar and Start menu, with APT and system-wide Flathub support.

The application modules use Ubuntu's Resolute APT archive wherever possible.
Google Chrome is downloaded from Google's official Debian package endpoint.
Optional creative, development and gaming software is intentionally not part
of the base image.

The ISO builder requires host packages:

```bash
sudo apt-get update
sudo apt-get install debootstrap squashfs-tools grub-common grub-pc-bin \
  grub-efi-amd64-bin xorriso mtools
```

See [`scripts/iso/BUILD.md`](scripts/iso/BUILD.md) for details.

## Wallpaper assets

The WIP12 wallpaper images are not included in this repository because their
redistribution terms have not been verified. To build with the bundled wallpaper
step enabled, obtain the images under terms that permit redistribution and place
the PNG files in `scripts/chroot/wallpapers/` before running `chroot.sh`.

## License

No repository-wide license has been declared yet. Unless a file states
otherwise, do not assume that the contents are available for unrestricted
reuse or redistribution.

## Sbeam Store and Flatpak

The SbeamOS image build installs Sbeam Store from its signed-by-checksum GitHub Release Debian asset. The package supplies the native Store application, desktop launcher and runtime dependencies, including Flatpak and PolicyKit. The image build registers Flathub as a **system-wide** Flatpak remote (`flatpak remotes --system`); Flatpak applications are installed into the shared system installation rather than a per-user Flatpak installation. The current Store release asset is amd64, so the image integration explicitly checks the build architecture and fails rather than silently omitting the Store on another architecture.

After installation, launch **Sbeam Store** from the applications menu to browse APT and Flathub applications. Flatpak install, remove and update operations request administrator authorization through PolicyKit.
