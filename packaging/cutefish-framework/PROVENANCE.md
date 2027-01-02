# cutefish-framework source and licensing provenance

## Upstream source pins

- Framework: https://github.com/cutefishos/cutefish-framework
- Immutable Framework commit: `60d51bc5b8f078bdf02e86c9161fa7ba614c00c4`.
- PDFium: `99da130a26ad610843d041a509efd8ea68cc05b7` (branch reference `chromium/8158`).
- Chromium build headers: `0c62137b8623a3fab2c6aa5d7c94f719b3aa31f6`.
- Dragonbox: `beeeef91cf6fef89a4d4ba5e95d47ca64ccb3a44`.
- fast_float: `42f254836ee416ffcf2f4e6576260003ac33d48c`.
- RPM Version: `1.0+git20261227180457.60d51bc`.

The source-preparation script resolves every input to the immutable revision above. The RPM build consumes Source0 and does not run network fetch helpers.

## Bundled and system dependencies

Bundled source/license inventory prepared by `prepare-sources.sh`:

- Cutefish Framework — BSD-3-Clause (`LICENSES/cutefish-framework-BSD-3-Clause.txt`).
- PDFium — BSD-3-Clause (`LICENSES/pdfium-BSD-3-Clause.txt`).
- Anti-Grain Geometry 2.3 — permissive upstream AGG 2.3 terms (`LICENSES/agg23.txt`; declared as `LicenseRef-AGG-2.3`).
- C++ Big Integer Library — Matt McCutchen waived copyright and placed the library in the public domain (`LICENSES/bigint-public-domain.txt`; declared as `LicenseRef-Matt-McCutchen-Public-Domain`).
- FreeType `pstables.h` convenience header shipped in PDFium's `third_party/freetype` tree — FreeType Project License (FTL), preserved as `LICENSES/freetype-FTL.txt`.
- Dragonbox — dual-licensed under Apache-2.0 WITH LLVM-exception OR Boost Software License 1.0; both upstream notices are preserved in Source0 and the runtime RPM.
- fast_float — MIT notice, preserved.
- Chromium build configuration headers are fetched from the pinned Chromium revision and retain their upstream copyright/license headers in Source0.

Abseil, Highway, PipeWire, Fontconfig, FreeType runtime, HarfBuzz, lcms2, OpenJPEG, libjpeg, zlib, ICU and PNG are linked or consumed from Fedora system packages as declared by BuildRequires/pkg-config; they are not copied as bundled library implementations into the runtime package.

The SPEC License expression covers the bundled runtime code and notices:
`BSD-3-Clause AND (Apache-2.0 WITH LLVM-exception OR BSL-1.0) AND MIT AND FTL AND LicenseRef-AGG-2.3 AND LicenseRef-Matt-McCutchen-Public-Domain`.

## Build and publication evidence

- Previously published Release 2: `1.0+git20261227180457.60d51bc-2.fc45`.
- COPR build [11604555](https://copr.fedorainfracloud.org/coprs/build/11604555) succeeded for `fedora-45-x86_64`.
- Release 2 SRPM SHA-256: `103e6bf1f2ad5c96ede280f5e07fe9c1b6b3c60dc1d176bbe106bf166120ec77`.
- Release 2 COPR SRPM: [download](https://download.copr.fedorainfracloud.org/results/ikarelin/fedora-cutefish/srpm-builds/11604555/cutefish-framework-1.0git20261227180457.60d51bc-2.fc45.src.rpm).

Release 2 predates the FreeType FTL notice correction. Release 3 added the missing notice and hardened source preparation; Release 3 succeeded in COPR build 11657885. Release 4 corrects Dragonbox's SPDX expression and succeeded in COPR build 11657951 for fedora-45-x86_64.


## Release 3 local build evidence — 2027-01-02

- Source0 SHA-256: `fc2cbc35a95e86e82e6adf5df8cda72db629df4e78963c8b8b0a020e564b8467`.
- SRPM SHA-256: `4c6517598b73452990728eb2dcc2986b5da528813e9e99658c31d5eabbce9bdb`.
- Runtime RPM SHA-256: `5196426a59f0e3fbfb60231a79e1631759b91efde32bae09e6de01faed83fb5c`.
- Devel RPM SHA-256: `67c08393fdc199a652ed7073b3a23c77c485cc957dbab305b67fa8b3a521b430`.
- Local Fedora 45 binary build succeeded; extracted RPMs passed ELF dependency checks and the downstream CMake consumer.
- Release 3 succeeded in COPR build 11657885 and its audited source packaging is present in the public repository.


## Release 4 license-expression correction — 2027-01-02

Release 3 preserved both Dragonbox license texts but expressed the alternatives as an AND and omitted the LLVM exception identifier. Release 4 corrects the SPDX expression to `(Apache-2.0 WITH LLVM-exception OR BSL-1.0)`. This is a metadata correction; no source files or license payloads change. The Fedora 45 `rpmspec -P` parser accepts the expression. Release 4 completed SRPM/COPR validation on 2027-01-02. GitHub Actions run #11 (https://github.com/ikarelin/fedora-cutefish/actions/runs/53290534846) succeeded on private main commit 5966f424fdbbc6178fcdfddb698ad3e827776e52. The exact submitted SRPM SHA-256 is 48b4b679a4b553eef011800c0c275acff4722e1dfa84f37cae4e8dc2f6c1182c. COPR build 11657951 (https://copr.fedorainfracloud.org/coprs/build/11657951) succeeded for fedora-45-x86_64; source RPM: https://download.copr.fedorainfracloud.org/results/ikarelin/fedora-cutefish/srpm-builds/11657951/cutefish-framework-1.0git20261227180457.60d51bc-4.fc45.src.rpm. Published NEVRA: cutefish-framework-1.0+git20261227180457.60d51bc-4.fc45 (runtime and devel subpackages).
