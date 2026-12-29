# Source and licensing provenance

- Upstream project: https://github.com/cutefishos/calendar
- Immutable source commit: `8a61133b670160ec7247908455305533ff6d268a`
- Source archive: https://github.com/cutefishos/calendar/archive/8a61133b670160ec7247908455305533ff6d268a.tar.gz
- Upstream root license at that exact commit: BSD-3-Clause (`LICENSE`, copyright 2026 Reion Wong).
- The 81 inspected source and test files carry `SPDX-License-Identifier: BSD-3-Clause`; the pinned archive contains one license/notice file, the root `LICENSE`.
- The RPM installs that upstream notice with `%license LICENSE`.
- No downstream patch is applied. The SPEC's `%prep` stage makes one Fedora-specific edit to the staged reminder `.desktop` file, changing `OnlyShowIn=Cutefish;` to `OnlyShowIn=X-Cutefish;`; the upstream source archive itself is unchanged.
- Generated deterministic Source0 archive with `SOURCE_DATE_EPOCH=0`: `calendar-1.0+git20261222143302.8a61133.tar.gz`, SHA-256 `7da56ac7b7e7fcae71b2bdbbe956e66012f4fdb99b6e3d95632686cc76926b5d`.

This record describes the pinned source snapshot and the files reviewed for this package; it does not assert a license for the repository as a whole.
