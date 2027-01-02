# Fedora Cutefish Spin

An independent Fedora-based project bringing the Cutefish desktop environment to Fedora Linux.

Fedora Cutefish Spin combines Fedora's system base with the Cutefish desktop, Fedora-native packaging, and project-maintained integration. The goal is to make the work transparent and buildable from public source.

> **Development status:** early development. RPM packages for the current Fedora 45 target have been published to COPR. A distributable Live/Install ISO is not currently available; ISO work is on hold while the build process and publication infrastructure are prepared.

## Project goals

- Integrate the Cutefish desktop with Fedora Linux.
- Maintain Fedora-native RPM packaging and system integration.
- Track upstream Cutefish versions and source revisions rather than inventing a separate version scheme.
- Keep packaging, build instructions, and product documentation in one public repository.
- Make the build process inspectable and repeatable.

## Repository organization

Fedora Cutefish Spin is maintained as **one product repository**, not as a collection of separate Git repositories for individual Cutefish components.

Each supported component has its own directory inside the repository. Component-specific packaging files, Fedora patches, source-preparation scripts, and maintenance notes stay grouped together. Shared build infrastructure, manifests, system integration, documentation, and ISO configuration live in separate top-level directories.

The intended packaging layout is:

```text
packaging/
  <component>/
    <component>.spec
    patches/
    prepare-sources.sh
    README.md
```

The exact files in a component directory depend on that component. The public repository will be populated only with files that have passed technical, licensing, provenance, and security review. Upstream projects remain independently maintained at their original locations; this repository contains Fedora's downstream packaging and integration work.

## Current platform

- **Target:** Fedora Linux 45
- **Architecture:** x86_64
- **Package repository:** [Fedora Cutefish on COPR](https://copr.fedorainfracloud.org/coprs/ikarelin/fedora-cutefish/)
- **Source repository:** this repository

The published RPM set is under active integration and acceptance work. Package availability does not mean that a complete desktop installation or a Live/Install image has passed all hardware and clean-install testing.

## Project status

- The 20 components in the current upstream Cutefish build order have been built and published for Fedora 45 in COPR. Their source packaging is being migrated into this repository after file-level technical, licensing, provenance, and security review.
- The audited public packaging entries are `calculator`, `calendar`, `cutefish-clock`, `cutefish-core`, `cutefish-disk-utility`, `cutefish-dm`, `cutefish-framework`, `cutefish-qt-plugins`, `cutefish-toolkit`, and `xdg-desktop-portal-cutefish`. The display-manager downstream PAM patch is separately licensed under BSD-3-Clause with project-level attribution documented in its component directory; remaining components are added only after their individual review gates pass.
- `cutefish-toolkit` Release 2, `cutefish-framework` Release 4, and `cutefish-core` Release 2 have completed successful Fedora 45 COPR builds. Their audited source packaging is present in this repository; Framework Release 4 corrects the Dragonbox SPDX expression (COPR build 11657951), and Core Release 2 is COPR build 11657987. Binary RPMs and internal build logs are intentionally not committed.
- Desktop integration and clean-install acceptance are still in progress.
- Public Live/Install Kickstart and build tooling are now included under `iso/`. The first new build is authorized after the public source migration is complete, but has not yet been run from this checkout. No ISO download is offered as a release.
- The project follows the upstream Cutefish version and source-revision policy, with one continuous nightly development line.

## Upstream project

Fedora Cutefish Spin is a downstream integration project. The desktop environment and its applications originate from the [Cutefish project](https://cutefish.org/).

Useful upstream resources:

- [Cutefish website](https://cutefish.org/)
- [Cutefish source organization](https://github.com/cutefishos)
- [Build from source](https://cutefish.org/docs/building/)
- [Architecture documentation](https://cutefish.org/docs/architecture/)

## Project documentation

Public documentation is being prepared alongside the packaging and build infrastructure. It will cover:

- project overview, goals, and current limitations;
- system architecture and component inventory;
- upstream sources, revisions, and licensing information;
- Fedora RPM packaging and COPR publication;
- independent build instructions and validation;
- installation and user documentation when an installable image is ready.

Until these documents are published, the repository contents and commit history are the authoritative public record of available implementation work.

## Contributing

Contribution guidelines and security-reporting instructions will be added after the project's support and review process is established. Please use GitHub Issues for actionable bug reports or proposals and include the Fedora version, package version, and relevant logs where appropriate. Do not include passwords, tokens, private keys, or other sensitive information in issues.

## Project identity and trademarks

Fedora Cutefish Spin is an independent community project. It is **not affiliated with, endorsed by, or sponsored by the Fedora Project or Red Hat, Inc.**, and it is **not an official Cutefish release**. Fedora and Red Hat are trademarks of their respective owners. Cutefish names and marks belong to their respective owners. References to upstream projects are for identification and attribution.

This project does not claim ownership of upstream Cutefish software. Applicable licenses and copyright notices for individual components will be documented with the corresponding source and packaging materials.

## License

Licensing for this repository is being reviewed. No blanket license is asserted here for upstream code, third-party materials, or assets. See the license and attribution information supplied with each component once the audit is complete.
