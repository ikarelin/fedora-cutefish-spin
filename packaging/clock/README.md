# cutefish-clock — Fedora 45 packaging

- Upstream: https://github.com/cutefishos/clock
- Pinned commit: `1c19161b022875a6d1029b365e934e8fd3245286`
- License: BSD-3-Clause
- Build: CMake + Ninja, C++20
- Target: Fedora 45 x86_64

The package reuses the already accepted immutable Cutefish Toolkit runtime/devel RPMs; Toolkit and Framework are not rebuilt. Additional build dependencies include ICU, PipeWire development headers, gettext, GoogleTest and desktop-file-utils. Runtime requires PipeWire libraries and Toolkit.

The RPM contains:
- `/usr/bin/cutefish-clock`
- `/usr/bin/cutefish-clock-alarms`
- main desktop entry
- two session D-Bus service descriptors
- alarm-service XDG autostart entry
- gettext catalogs and BSD-3-Clause license.

Upstream's alarm autostart entry uses `OnlyShowIn=Cutefish;`, which desktop-file-utils rejects because vendor-specific desktop environment identifiers must use the `X-` prefix. The source preparation step makes the narrowly scoped downstream change to `OnlyShowIn=X-Cutefish;`; upstream source remains pinned and unchanged.

Two additional tracked downstream patches address issues exposed by the full Fedora 45 test run:
- `0001-pt-br-done-label-fit.patch`: changes the Brazilian Portuguese timer completion label from `Concluído` to the concise `Pronto`, which fits the fixed timer-card label area. No layout tests are disabled.
- `0002-citydatabase-locale-name.patch`: corrects the test's stale ASCII expectation `Sao Paulo` to ICU's correctly localized `São Paulo`. Production city data and logic are unchanged.

All three changes are applied to the staged source archive; the immutable upstream commit remains unchanged.

All upstream test suites remain enabled: logic (alarms, service, stopwatch, store, timers, world), scenario (window, alarms, stopwatch, timers, world), layout (header, fit, alarms, stopwatch, timers, world). CTest runs under `dbus-run-session` to provide a private session bus. No tests are disabled.

Acceptance record: [docs/packaging/clock-acceptance.md](../../docs/packaging/clock-acceptance.md). **Status: ACCEPTED.** Run #16 passed all 10 workflow steps, including full CTest (217/217), source-complete SRPM/offline rebuild, clean Fedora 45 install and RPM/ELF audits.
