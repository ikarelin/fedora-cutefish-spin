# cutefish-qt-plugins — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/qt-plugins
- Immutable source commit: `cd204c6691456d5badbf57ffe03d4f03e7f368cd`
- Upstream license: BSD-3-Clause
- Target: Fedora 45 x86_64

The package provides:

- Cutefish Qt platform theme (system dark mode, fonts, icon/cursor themes and file chooser);
- Qt Widgets and Qt Quick touchpad scrolling libraries;
- SVG, HEIF/HEIC/AVIF and JPEG XL image format plugins.

The upstream project has no submodules and its CMake build does not fetch sources from the network. The source preparation script checks out the exact immutable Git commit, verifies it, removes Git metadata, and creates a deterministic Source0 archive.

## Fedora build and acceptance

The Fedora build enables all three upstream CTest targets and uses `dbus-run-session`. COPR build **11604599** succeeded for `fedora-45-x86_64`; the builder log records **3/3 tests passed**. The earlier clean Fedora 45 acceptance also verified all plugins, RPM ownership, `ldd -r`, and Qt image-plugin discovery for SVG, HEIF/HEIC/AVIF and JPEG XL.

This package is optional for the base Cutefish desktop and must not be added as a hard dependency of `cutefish-desktop` until runtime compatibility has been validated on the target system.

## Build source archive

```bash
bash packaging/cutefish-qt-plugins/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
