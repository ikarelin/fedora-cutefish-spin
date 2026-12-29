# xdg-desktop-portal-cutefish — Fedora 45

This directory contains the Fedora RPM packaging for the Cutefish XDG Desktop Portal backend.

- Upstream: https://github.com/cutefishos/xdg-desktop-portal-cutefish
- Pinned commit: `00b5828a55b5f103cfbe84dc91ee7011c965b1bb`
- License: BSD-3-Clause
- Build: CMake/Ninja, C++20
- Tests: CTest integration test launched under an isolated D-Bus session

The source preparation script downloads only the immutable commit archive, verifies the expected source/test/install inputs, records the pin, and creates a deterministic source tarball with SHA-256.

The RPM build reuses the already accepted Toolkit RPM. Core and File Manager RPM artifacts are reused for the clean-install integration test and runtime dependencies; none are rebuilt by this workflow.

The package installs the portal backend executable, portal descriptor, preferred-backend configuration, D-Bus activation service and systemd user unit. Runtime dependencies include the XDG portal frontend/GTK fallback, PipeWire, Cutefish Core and File Manager.

Acceptance requires a source-complete SRPM, offline rebuild, upstream CTest, clean Fedora 45 installation, desktop/D-Bus/systemd payload validation, ELF dependency audit and uploaded evidence. The package is not accepted until every gate passes.
