# Source provenance and licensing

## Upstream source

- Project: Cutefish Clock (`cutefish-clock`)
- Repository: https://github.com/cutefishos/clock
- Immutable source commit: `1c19161b022875a6d1029b365e934e8fd3245286`
- Upstream license: BSD-3-Clause
- Upstream copyright: Copyright 2026 Reion Wong
- The upstream `LICENSE` file is retained in the generated source archive and installed by the RPM as `%license`.

## Fedora downstream changes

The Fedora Cutefish Project maintains three narrowly scoped source adjustments:

1. The source-preparation script changes the alarm autostart desktop entry from `OnlyShowIn=Cutefish;` to `OnlyShowIn=X-Cutefish;`, satisfying desktop-file-utils' vendor-extension validation.
2. `patches/0001-pt-br-done-label-fit.patch` shortens the Brazilian Portuguese timer completion label from `Concluído` to `Pronto` so it fits the fixed timer-card label area.
3. `patches/0002-citydatabase-locale-name.patch` updates a test expectation from ASCII `Sao Paulo` to ICU's localized `São Paulo`; production city data and logic are unchanged.

The two tracked patches are separately licensed under BSD-3-Clause, Copyright 2026 Fedora Cutefish Project. The complete downstream license text is included in `LICENSE.fedora-patches`. This is project-level attribution only; no individual author is claimed. The patches are applied during deterministic source preparation and are included in the resulting source archive.

## Reproducibility and testing

`prepare-sources.sh` fetches only the immutable upstream commit, verifies expected source/test files, applies the documented changes, records `SOURCE-PINS.txt`, and creates a deterministic source archive. The source archive SHA-256 is recorded alongside it under ignored `artifacts/sources/`.

The package keeps upstream logic, scenario, layout and translated-fit CTest suites enabled. The accepted Fedora 45 test run passed 217/217 tests. Public transfer validation separately runs source preparation, SPEC expansion and RPM `%prep`; it is not a new full build or COPR submission.
