# Legacy SbeamOS GTK Installer

This is the original experimental GTK 3 installer prototype. It is retained
in the repository as a reference and fallback while the Calamares integration
is validated.

It is no longer installed in the Live ISO and is not the active installation
path. The prototype only supported destructive whole-disk GPT installation
with an EFI System Partition and ext4 root; it was not validated end-to-end
on physical hardware or under both BIOS and UEFI QEMU firmware.

Use disposable virtual disks for any experiments with this legacy code.
