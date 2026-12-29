# Source and licensing provenance

- Upstream project: https://github.com/cutefishos/cutefish-core
- Immutable source commit: `5db7496e881c5856eef68b04cd3fad52613eb035`
- Source archive: https://github.com/cutefishos/cutefish-core/archive/5db7496e881c5856eef68b04cd3fad52613eb035.tar.gz
- Upstream root license at that exact commit: BSD-3-Clause (`LICENSE`, copyright 2026 Reion Wong).
- The 160 inspected C++ source/header/QML files carry `SPDX-License-Identifier: BSD-3-Clause`; the pinned source archive contains one license/notice file, the root `LICENSE`.
- The RPM installs that upstream notice with `%license LICENSE`.
- No downstream source patch, submodule or bundled third-party source is used by this Fedora packaging.
- Generated deterministic Source0 archive with `SOURCE_DATE_EPOCH=0`: `cutefish-core-1.0+git20261227150122.5db7496.tar.gz`, SHA-256 `29fbc1fdde4e13a9fbaf25718d29e7fae8aed1447e6cc7245d2fffc111019a7a`.

Known build-coverage limitation: tests exist in several subdirectories but are not wired into the upstream root CMake build; the current Fedora SPEC does not run them. See the package README. This record describes the pinned source snapshot and the files reviewed for this package; it does not assert a license for the repository as a whole.
