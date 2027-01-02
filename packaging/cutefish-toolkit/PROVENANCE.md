# Source and licensing provenance

## Upstream inputs

- Project: https://github.com/cutefishos/cutefish-toolkit
- Immutable Toolkit commit: `6c8e76b97a6916f22db1ad47e849cb8795d8ec56`.
- Bundled Skia commit: `9512aca3e71f1f5b9d8148e3936b43e7213d3c91`.
- GN CIPD source revision: `b2afae122eeb6ce09c52d63f67dc53fc517dbdc8`.
- GN executable SHA-256 (Linux x86_64): `8fa12442a4d0fc4d754e89ec732aa015cdaf8d4bcbbedf68468c652531ea482c`.
- GN source license at the pinned revision: BSD-3-Clause (`LICENSE.gn`, The Chromium Authors).
- RPM version: `1.0+git20261227104552.6c8e76b`.

## Downstream change

`patches/0001-render-positioned-font-glyphs.patch` adds a positioned-glyph rasterization API used to preserve shaping and colour-glyph rendering. The patch is attributed to Igor Karelin and licensed under BSD-3-Clause; the exact notice is `LICENSE.fedora-patch`. Source preparation applies the patch with `--fuzz=0` against the immutable Toolkit commit.

## Third-party licensing

- Toolkit root `LICENSE`: BSD-3-Clause.
- Skia root `third_party/skia/LICENSE`: BSD-3-Clause.
- Statically linked `skcms`: BSD-3-Clause; its notice is installed in the runtime RPM.
- Enabled Skia Expat component (`skia_use_expat = true`): BSD-style Google notice at `third_party/skia/third_party/expat/LICENSE`; installed in the runtime RPM.
- `third_party/skia/third_party/etc1/LICENSE`: Apache-2.0. ETC1 is referenced by Skia test targets, not the configured production library graph; the source bundle retains this upstream directory and notice, so the SPEC license expression includes Apache-2.0.
- HarfBuzz is configured as a system dependency (`is_official_build = true` and `skia_use_system_harfbuzz` defaults true); the vendored HarfBuzz source is not linked into the runtime library. Its BSD notice remains in Source0 with the upstream source tree.
- Wuffs, Vulkan and CanvasKit are disabled/not part of the configured production graph; their BSD notices remain in Source0 with the upstream source tree. Their inclusion does not by itself mean their code is linked into the runtime library.

The GN executable is fetched from Google's CIPD distribution and pinned by source revision and binary SHA-256. Its exact-revision BSD-style license notice is copied into `third_party/gn/LICENSE` in Source0; it is a build tool and is not installed in the runtime RPM.

## Reproducibility and network boundary

`prepare-sources.sh` fetches the immutable Toolkit and Skia commits and the pinned GN tool, verifies the GN SHA-256, applies the patch without fuzz, and creates a normalized Source0 archive. The RPM `%build` stage consumes only Source0 and is intended to run without network access. The script's destructive cleanup is limited to the repository-owned `.work/cutefish-toolkit-source` directory.

## Fedora 45 COPR publication

- Published RPM EVR: `1.0+git20261227104552.6c8e76b-2.fc45`.
- Release 1 was submitted as COPR build 11657598 and completed successfully; it is superseded because an earlier build already used the same EVR.
- Release 2 was submitted as COPR build 11657619 and completed successfully in `fedora-45-x86_64`.
- GitHub Actions source preparation and SRPM validation: [Run #25](https://github.com/ikarelin/fedora-cutefish/actions/runs/53273950042).
- Source0 SHA-256 (Run #25): `caf3af3e50e0e8bf669b8aed54f9c4ab66b02b498b59dbf54ea189f365408139`.
- SRPM SHA-256 (Run #25): `0f69244ec65089e7c02de8294313a0ff61afc8d5867f678169d99c31423731cf`.
- COPR build: [11657619](https://copr.fedorainfracloud.org/coprs/build/11657619).
- Release 2 runtime and devel RPMs were installed on Fedora 45; `rpm -V` reported no differences. A downstream CMake consumer built and ran successfully, including the COLRv1 positioned-glyph test.
