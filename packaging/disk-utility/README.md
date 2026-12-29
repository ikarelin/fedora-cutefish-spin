# cutefish-disk-utility — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/disk-utility
- Immutable source commit: `130a2a8ef0c216615308adfc87f0f5a53c25986a`
- Upstream license: BSD-3-Clause
- Build: CMake, Ninja, C++20
- Target: Fedora 45 x86_64
- Runtime service: UDisks2

The package reuses the accepted immutable Cutefish Toolkit runtime/devel RPMs; Toolkit and Framework are not rebuilt. UDisks2 provides the disk-management D-Bus service. Filesystem utilities (e2fsprogs, exfatprogs, dosfstools, ntfs-3g, btrfs-progs and xfsprogs) remain optional, matching upstream behavior; unavailable formats are disabled rather than making installation fail.

Translations are collected with RPM's `%find_lang cutefish-disk-utility` macro. The RPM installs the executable, desktop entry and upstream BSD-3-Clause license.

Upstream documents that UDisks2 authorization prompts for credentials when required and protects the running system's disks/volumes from destructive operations. The Fedora package does not add privileged helpers or bypass UDisks2 authorization.

**All upstream test suites remain enabled:** logic, scenario and layout. CTest runs under `dbus-run-session` with Qt's offscreen platform. The upstream fake UDisks implementation is used; tests do not perform real disk writes. No tests are disabled or relaxed.

## Fedora 45 build

COPR build **11604927** succeeded for `fedora-45-x86_64`; its build log records **301/301 upstream tests passed**. A prior Fedora 45 clean-install acceptance verified the package's UDisks2 dependency, executable/desktop payload, translations and ELF linkage. The current pinned nightly snapshot is separately verified by the successful COPR build and test run.

## Build source archive

```bash
bash packaging/disk-utility/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
