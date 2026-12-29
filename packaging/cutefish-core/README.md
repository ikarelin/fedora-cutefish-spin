# cutefish-core — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/cutefish-core
- Immutable source commit: `5db7496e881c5856eef68b04cd3fad52613eb035`
- Upstream license: BSD-3-Clause
- Target: Fedora 45 x86_64

This package contains the Cutefish session launcher, Wayland session wrapper, application runtime, system services, screen recorder, Polkit agent, D-Bus activation/configuration, policies and desktop integration files.

The source preparation script downloads only the pinned upstream commit, verifies required source paths, records the commit and creates a deterministic Source0 archive. No downstream source patch or bundled third-party source is used by this package.

## Build dependencies

The Fedora RPM consumes the published `cutefish-toolkit-devel` and `cutefish-framework-devel` packages, plus CMake 3.22+, Ninja, GCC C++, pkgconf, gettext, systemd, ICU, Fontconfig, Wayland/protocols, FFmpeg, VA-API, DRM/GBM and PipeWire development files.

## Testing limitation

The pinned upstream tree contains several test directories, but its root CMake build does not currently register those test projects in the normal top-level build. The current RPM spec sets `BUILD_TESTING=OFF` and does not execute these tests. This is an explicit known coverage gap, not a claim that the tests passed. The package has been built and published in COPR, and its session/runtime components are exercised by the Cutefish graphical-session acceptance; wiring and running the upstream test projects remains follow-up work.

## Fedora 45 package

COPR build **11604620** succeeded for `fedora-45-x86_64`. The current Release 2 package is used by the accepted Cutefish desktop session. The source package and RPM metadata retain the upstream BSD-3-Clause notice.

## Build source archive

```bash
bash packaging/cutefish-core/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
