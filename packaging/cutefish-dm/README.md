# cutefish-dm Fedora RPM

Fedora packaging for the Cutefish display manager and its PAM login helper,
Wayland greeter session wrapper, system service and D-Bus policy.

- Upstream: https://github.com/cutefishos/cutefish-dm
- Pinned upstream commit: `4e6adca9208b4ee2a5136ce654fdf9b10a9259ae`
- Upstream license: BSD-3-Clause

## Fedora integration

The source archive is generated from the immutable upstream commit and keeps
the upstream tree pristine. Fedora changes are maintained in
`fedora-pam.patch` and applied once by RPM's `Patch0` during `%prep`.
The patch is included in the SRPM, so rebuilding an SRPM does not require
fetching the upstream source again.

The Fedora adaptation:

- Installs the vendor PAM service files in `/usr/lib/pam.d`, leaving
  authselect-managed files in `/etc/pam.d` untouched.
- Uses Fedora's `password-auth`, `system-auth` and `postlogin` stacks
  instead of Debian's `common-*` files.
- Reads the system locale from `/etc/locale.conf`.
- Creates the dedicated `cutefish-greeter` account with `sysusers.d` and
  prepares its state directory with `tmpfiles.d`.
- Uses systemd-managed runtime and state directories for the daemon.
- Ships a minimal SELinux file-context module that labels only
  `/usr/bin/cutefish-dm` as Fedora's existing `xdm_exec_t` entrypoint.
  It adds no allow rules, custom permissive domain or SELinux boolean.
- Orders PAM's SELinux close/open operations to match Fedora's login stack,
  so namespace and authselect session modules execute in the intended
  security context.
- Installs the SELinux module on package installation and removes it only
  on final package erase, not during upgrade.

The package does not select or enable the display manager from RPM scriptlets.
System administrator configuration remains responsible for choosing the
display manager.

## Build

From the repository root:

```bash
bash packaging/cutefish-dm/prepare-sources.sh
rpmbuild -ba packaging/cutefish-dm/cutefish-dm.spec
```

The source preparation script writes the source archive and SHA-256 checksum
under `artifacts/sources/`. The SPEC runs the upstream test suite with CTest.

## Review and testing

Before using this package on a production system, validate the PAM stacks
against the active Fedora authselect profile and test installation,
upgrade/downgrade and final removal with SELinux enforcing. In particular,
verify that the `cutefish_dm` policy module remains loaded during package
upgrades and is removed only when the package is finally erased.
