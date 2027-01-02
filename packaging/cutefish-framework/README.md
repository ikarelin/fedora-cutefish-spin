# cutefish-framework — Fedora 45 RPM

Fedora source preparation and RPM packaging for the upstream Cutefish Framework. It builds against the matching Toolkit snapshot and packages the runtime libraries, PDF thumbnailer and its shared-mime registration, plus `cutefish-framework-devel` CMake interfaces.

## Nightly source identity

- Upstream commit: `60d51bc5b8f078bdf02e86c9161fa7ba614c00c4`.
- RPM Version: `1.0+git20261227180457.60d51bc`.
- PDFium revision: `99da130a26ad610843d041a509efd8ea68cc05b7`.
- Chromium build revision: `0c62137b8623a3fab2c6aa5d7c94f719b3aa31f6`.
- Dragonbox revision: `beeeef91cf6fef89a4d4ba5e95d47ca64ccb3a44`.
- fast_float revision: `42f254836ee416ffcf2f4e6576260003ac33d48c`.

The source-preparation script reproduces the pinned upstream PDFium fetch inputs: it checks out the immutable PDFium revision, fetches the matching Chromium build headers, and pins Dragonbox and fast_float. The RPM `%build` consumes Source0 only and does not access the network. Third-party notices are collected into the source archive and installed under the package license directory.

## Build

```bash
bash packaging/cutefish-framework/prepare-sources.sh
rpmbuild -bs packaging/cutefish-framework/cutefish-framework.spec
```

COPR performs the Fedora 45 isolated RPM build and hosts the signed repository. Build IDs, source checksums and artifact checksums are recorded in `docs/builds/`.


## Publication and maintenance status

The currently published source snapshot is `1.0+git20261227180457.60d51bc-2.fc45`, COPR build [11604555](https://copr.fedorainfracloud.org/coprs/build/11604555), which succeeded for `fedora-45-x86_64`. A packaging audit identified a missing FreeType FTL notice and an unsafe caller-selected cleanup path in source preparation. Release 3 fixes both findings and has now completed a successful local Fedora 45 binary build. The extracted RPM payload passed the CMake consumer and ELF dependency checks. Release 3 completed successful COPR build 11657885 and its audited source packaging was transferred to the public repository.


Release 3 local validation (2027-01-02):
- Local Fedora 45 binary build succeeded.
- Runtime RPM SHA-256: `5196426a59f0e3fbfb60231a79e1631759b91efde32bae09e6de01faed83fb5c`.
- Devel RPM SHA-256: `67c08393fdc199a652ed7073b3a23c77c485cc957dbab305b67fa8b3a521b430`.
- Extracted package payload: all 14 shared libraries have no missing ELF dependencies; packaged CMake consumer configures, builds, links and runs.
- DNF upgrade/install transaction simulation is clean. Host installation was not performed.
- COPR build 11657885 succeeded for `fedora-45-x86_64`; Release 3 source packaging is public.


## License metadata correction

Release 3 already carries the complete license texts. Release 4 corrects the SPDX expression for Dragonbox's dual licensing to `(Apache-2.0 WITH LLVM-exception OR BSL-1.0)`; both upstream notices remain preserved in the generated source archive and installed runtime license directory. Release 4 completed successful Fedora 45 COPR build 11657951; it corrects the Dragonbox SPDX expression without changing source or license payloads.
