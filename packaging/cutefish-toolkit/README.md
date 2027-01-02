# cutefish-toolkit — Fedora 45 RPM

The Fedora package builds the pinned upstream Cutefish Toolkit and its Skia dependency from a complete, offline RPM source archive. It produces the runtime libraries and the `cutefish-toolkit-devel` headers/CMake metadata package.

## Source identity and licensing

See [PROVENANCE.md](PROVENANCE.md) for immutable source pins, downstream patch attribution, third-party notices and build-input licensing. The package's source license expression is `BSD-3-Clause AND Apache-2.0` because the retained Skia source bundle includes the ETC1 Apache-2.0 notice, even though ETC1 is not part of the configured production library graph.

## Prepare source archive

```bash
bash packaging/cutefish-toolkit/prepare-sources.sh
```

The optional first argument selects the output directory. The script owns and recreates only `.work/cutefish-toolkit-source` under the repository root. It verifies the pinned GN executable hash and applies the downstream patch with zero fuzz.

## Build SRPM

```bash
rpmbuild -bs packaging/cutefish-toolkit/cutefish-toolkit.spec
```

The RPM build must not fetch sources during `%build`; all pinned inputs are included in Source0.

## Published Fedora 45 build

The validated package release is `1.0+git20261227104552.6c8e76b-2.fc45`. Runtime and devel RPMs were published through COPR build [11657619](https://copr.fedorainfracloud.org/coprs/build/11657619). The local Fedora 45 installation passed RPM verification and a downstream CMake consumer test. See [PROVENANCE.md](PROVENANCE.md) for source identity, hashes, licenses and publication evidence.
