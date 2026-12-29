# cutefish-calculator — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/calculator
- Immutable source commit: `64108a808b11a234a04659680d50d75433e0e6fc`
- Upstream license: BSD-3-Clause
- Build: CMake, Ninja, C++20
- Target: Fedora 45 x86_64
- Runtime dependency: Fedora Cutefish Toolkit (`cutefish-toolkit`)

The source preparation script downloads only the pinned upstream commit, verifies the application sources and all three upstream GoogleTest targets, records the source pin, and creates a deterministic Source0 archive. No downstream source patch or inline source transformation is applied.

All upstream test targets remain enabled:

- `calculator-logic-tests` — arithmetic, decimal and evaluator behavior;
- `calculator-scenario-tests` — keyboard, keypad and menu interactions;
- `calculator-layout-tests` — headless UI geometry.

CTest runs with Qt's offscreen platform. The Fedora build uses Inter fonts for deterministic layout tests and validates the installed desktop entry and RPM payload.

## Fedora 45 acceptance

The accepted Fedora 45 x86_64 package passed all **43 upstream tests**, source-complete SRPM creation, offline rebuild, clean installation, desktop-file validation, RPM payload ownership and ELF/runtime dependency audits. The runtime package is published in the project's COPR repository.

## Build source archive

From the repository root:

```bash
bash packaging/calculator/prepare-sources.sh
```

The script writes the pinned source archive and SHA-256 file under `artifacts/sources/` (ignored by Git). See [source and licensing provenance](PROVENANCE.md).
