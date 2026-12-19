# SbeamOS Application Technology Standard

## Core desktop applications

SbeamOS core desktop applications use **Rust + GTK 4**.

- Rust is the implementation language for application logic and system integration.
- GTK 4, through the gtk-rs bindings, is the native desktop UI toolkit.
- GLib and GIO provide the event loop, asynchronous primitives, settings and desktop integration.
- GNOME services and established system utilities should be reused where appropriate instead of reimplementing mature system functionality.
- Core applications are shipped as native executables with desktop-entry files; they are not Python-launched applications, web wrappers or Electron bundles.

This standard applies to Sbeam Center, Sbeam Performance, Sbeam Recovery, Sbeam Store, Sbeam Hub and Sbeam AI.

## Build and packaging

- Keep each application in its own Cargo package under `apps/`.
- Commit `Cargo.lock` for reproducible application builds.
- Build release binaries on the host with the Rust toolchain and GTK 4 development files.
- Install only the runtime libraries needed by the resulting executable into the target RootFS.
- Keep build tools and development headers out of the installed desktop image.
- Shell and Python remain acceptable for build orchestration, maintenance scripts and prototypes, but not as the implementation language of core desktop applications.

## UI and integration

- Follow the SbeamOS Aurora design language and support GNOME light/dark appearance preferences.
- Prefer GTK-native widgets and accessibility support.
- Integrate with GNOME through GIO, desktop entries, standard settings and existing system services.
- Avoid introducing a second desktop UI framework for core system applications without an explicit architecture decision.
