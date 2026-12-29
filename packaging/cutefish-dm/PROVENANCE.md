# Source provenance and licensing

## Upstream source

- Project: Cutefish Display Manager (`cutefish-dm`)
- Repository: https://github.com/cutefishos/cutefish-dm
- Immutable source commit: `4e6adca9208b4ee2a5136ce654fdf9b10a9259ae`
- Upstream license: BSD-3-Clause
- Upstream copyright notice: Copyright 2026 Reion Wong
- The upstream `LICENSE` file is retained in the generated source archive and installed by the RPM as `%license`.

## Fedora downstream changes

`fedora-pam.patch` is a downstream adaptation maintained by the **Fedora Cutefish Project** and is separately licensed under BSD-3-Clause. Copyright: **Copyright 2026 Fedora Cutefish Project**. This is project-level attribution; no individual author is claimed.

The patch adapts installation paths for Fedora vendor PAM files, replaces Debian `common-*` PAM includes with Fedora authselect stacks, adjusts locale configuration, integrates systemd runtime/state directories, orders PAM SELinux session operations, and adds Fedora display-manager conflict ordering and Cutefish user-session lifecycle handling. It is applied once through RPM `Patch0` during `%prep`.

The patch is distributed under the BSD 3-Clause License. The complete downstream license text and copyright notice are included in `LICENSE.fedora-patch`; retain that file with the patch in source redistributions.

## Other packaging files

The RPM spec, source-preparation script, sysusers/tmpfiles definitions, systemd user targets, and SELinux policy source are Fedora packaging/integration materials maintained by the Fedora Cutefish Project. They are not represented as upstream files. The package does not bundle third-party source code beyond the pinned upstream source archive.

## Reproducibility

`prepare-sources.sh` fetches only the immutable upstream commit and emits a deterministic source archive. Its SHA-256 checksum is recorded alongside the generated archive under the ignored `artifacts/sources/` directory; build artifacts are not committed.
