#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/calendar-source}"
OUTPUT_DIR="${2:-${ROOT}/artifacts/sources}"

# Keep cleanup and generated artifacts within dedicated repository directories.
WORKDIR="$(realpath -m -- "$WORKDIR")"
case "$WORKDIR" in
  "$ROOT"/.work/*) ;;
  *) echo "ERROR: WORKDIR must be a child of $ROOT/.work" >&2; exit 1 ;;
esac

OUTPUT_DIR="$(realpath -m -- "$OUTPUT_DIR")"
case "$OUTPUT_DIR" in
  "$ROOT"/artifacts/*) ;;
  *) echo "ERROR: OUTPUT_DIR must be a child of $ROOT/artifacts" >&2; exit 1 ;;
esac

UPSTREAM_URL="https://github.com/cutefishos/calendar"
UPSTREAM_COMMIT="8a61133b670160ec7247908455305533ff6d268a"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
archive="$WORKDIR/upstream.tar.gz"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 "$ARCHIVE_URL" -o "$archive"
test -s "$archive"
mkdir -p "$WORKDIR/calendar"
tar -xzf "$archive" --strip-components=1 -C "$WORKDIR/calendar"

for required in CMakeLists.txt LICENSE README.md cutefish-calendar.desktop cutefish-calendar-reminders.desktop \
    src/main.cpp src/remindersmain.cpp src/reminderservice.cpp src/calendarmodel.cpp \
    tests/CMakeLists.txt tests/logic/core_test.cpp tests/logic/reminders_test.cpp \
    tests/scenarios/calendars_test.cpp tests/scenarios/editor_test.cpp \
    tests/scenarios/events_test.cpp tests/scenarios/views_test.cpp \
    tests/layout/layout_test.cpp tests/layout/capture.cpp po/cutefish-calendar.pot; do
  test -s "$WORKDIR/calendar/$required" || {
    echo "ERROR: missing required upstream source: $required" >&2
    exit 1
  }
done

grep -F 'project(cutefish-calendar VERSION 1.0' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'find_package(CutefishToolkit REQUIRED)' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'pkg_check_modules(LIBICAL REQUIRED IMPORTED_TARGET libical)' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'pkg_check_modules(ICU REQUIRED IMPORTED_TARGET icu-uc icu-i18n)' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'pkg_check_modules(CURL REQUIRED IMPORTED_TARGET libcurl)' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'add_executable(cutefish-calendar src/main.cpp)' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'add_executable(cutefish-calendar-reminders' "$WORKDIR/calendar/CMakeLists.txt"
grep -F 'add_executable(calendar-logic-tests' "$WORKDIR/calendar/tests/CMakeLists.txt"
grep -F 'add_executable(calendar-scenario-tests' "$WORKDIR/calendar/tests/CMakeLists.txt"
grep -F 'add_executable(calendar-layout-tests' "$WORKDIR/calendar/tests/CMakeLists.txt"
grep -F 'dbus-run-session -- ctest --output-on-failure' "$WORKDIR/calendar/README.md"
grep -F 'DESTINATION ${CMAKE_INSTALL_FULL_SYSCONFDIR}/xdg/autostart' "$WORKDIR/calendar/CMakeLists.txt"

cat > "$WORKDIR/calendar/SOURCE-PINS.txt" <<PINS
Cutefish Calendar source bundle
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
License: BSD-3-Clause
Build dependencies: accepted Fedora 45 cutefish-toolkit RPMs, libical-devel, libicu-devel, libcurl-devel
Runtime dependencies: cutefish-toolkit, libical, ICU, libcurl (RPM ELF dependencies)
Test dependencies: GoogleTest, D-Bus session bus
Test targets: calendar-logic-tests, calendar-scenario-tests, calendar-layout-tests
Applications: cutefish-calendar, cutefish-calendar-reminders
PINS

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
output="$OUTPUT_DIR/calendar-1.0+git20261222143302.8a61133.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner -C "$WORKDIR" -cf - calendar | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"
printf 'Repository: %s\nCommit: %s\nArchive: %s\n' "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" > "$OUTPUT_DIR/calendar-source-pins.txt"
echo "Created $output"
cat "$OUTPUT_DIR/calendar-source-pins.txt"
