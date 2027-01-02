# cutefish-core — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/cutefish-core
- Immutable source commit: `5db7496e881c5856eef68b04cd3fad52613eb035`
- RPM: `1.0+git20261227150122.5db7496-2.fc45`
- Upstream license: BSD-3-Clause
- Target: Fedora 45 x86_64
- COPR build: [11657987](https://copr.fedorainfracloud.org/coprs/ikarelin/fedora-cutefish/build/11657987/)

This package contains the Cutefish session launcher, Wayland session wrapper, application runtime, system services, screen recorder, Polkit agent, D-Bus activation/configuration, policies and desktop integration files.

The source preparation script downloads only the pinned upstream commit, verifies required source paths, records the commit and creates a deterministic Source0 archive. It verifies the normalized Source0 SHA-256 before producing the archive checksum. No downstream source patch or bundled third-party source is used by this package.

## Build dependencies

The Fedora RPM consumes the published `cutefish-toolkit-devel` and `cutefish-framework-devel` packages, plus CMake 3.22+, Ninja, GCC C++, pkgconf, gettext, systemd, ICU, Fontconfig, Wayland/protocols, FFmpeg, VA-API, DRM/GBM and PipeWire development files.

## Testing limitation

The pinned upstream tree contains several test directories, but its root CMake build does not currently register those test projects in the normal top-level build. The current RPM spec sets `BUILD_TESTING=OFF` and does not execute these tests. This is an explicit known coverage gap, not a claim that the tests passed. The package has completed a successful Fedora 45 COPR build; wiring and running the upstream test projects remains follow-up work.

## Fedora 45 package

COPR build **11657987** succeeded for `fedora-45-x86_64`. It built `cutefish-core-1.0+git20261227150122.5db7496-2.fc45`. The exact submitted SRPM SHA-256 is `30544ded97240df11d192086ec1722313f482c38a6ae3c22373cf532e76514a0`.

## Build source archive

```bash
bash packaging/cutefish-core/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
