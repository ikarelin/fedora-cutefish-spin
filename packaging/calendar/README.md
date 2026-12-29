# cutefish-calendar — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/calendar
- Immutable source commit: `8a61133b670160ec7247908455305533ff6d268a`
- Upstream license: BSD-3-Clause
- Build: CMake, Ninja, C++20
- Target: Fedora 45 x86_64
- Runtime dependency: Fedora Cutefish Toolkit (`cutefish-toolkit`)

The source preparation script downloads only the pinned upstream commit, verifies the application sources, both desktop entries and all three upstream test targets, records the source pin, and creates a deterministic Source0 archive. The source archive remains pristine. The RPM `%prep` stage applies one Fedora desktop integration adjustment to the staged reminder autostart entry: `OnlyShowIn=Cutefish;` becomes `OnlyShowIn=X-Cutefish;`, the vendor-prefixed desktop environment identifier.

All upstream test targets remain enabled: logic, scenario and headless layout tests. CTest runs under `dbus-run-session`; no test cases or targets are disabled.

## Fedora 45 build

COPR build **11605479** succeeded for `fedora-45-x86_64`; its build log records **92/92 upstream tests passed**. The earlier Fedora 45 clean-install acceptance for the Calendar package is documented in the package history; the current pinned nightly snapshot is separately verified by the successful COPR build and test run.

## Build source archive

```bash
bash packaging/calendar/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
