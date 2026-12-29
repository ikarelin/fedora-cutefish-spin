#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/clock-source}"
OUTPUT_DIR="${2:-${ROOT}/artifacts/sources}"

# Destructive cleanup and generated artifacts are restricted to repository-local paths.
ROOT_REAL="$(realpath -e "$ROOT")"
WORKDIR_REAL="$(realpath -m "$WORKDIR")"
OUTPUT_DIR_REAL="$(realpath -m "$OUTPUT_DIR")"
case "$WORKDIR_REAL/" in
  "$ROOT_REAL"/.work/*/) ;;
  *) echo "ERROR: WORKDIR must be inside repository .work/: $WORKDIR_REAL" >&2; exit 1 ;;
esac
case "$OUTPUT_DIR_REAL/" in
  "$ROOT_REAL"/artifacts/*/) ;;
  *) echo "ERROR: OUTPUT_DIR must be inside repository artifacts/: $OUTPUT_DIR_REAL" >&2; exit 1 ;;
esac
WORKDIR="$WORKDIR_REAL"
OUTPUT_DIR="$OUTPUT_DIR_REAL"
UPSTREAM_URL="https://github.com/cutefishos/clock"
UPSTREAM_COMMIT="1c19161b022875a6d1029b365e934e8fd3245286"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 "$ARCHIVE_URL" -o "$WORKDIR/upstream.tar.gz"
test -s "$WORKDIR/upstream.tar.gz"
mkdir -p "$WORKDIR/clock"
tar -xzf "$WORKDIR/upstream.tar.gz" --strip-components=1 -C "$WORKDIR/clock"

for required in CMakeLists.txt LICENSE README.md cutefish-clock.desktop org.cutefish.Clock.service.in \
  cmake/EmbedIcons.cmake src/main.cpp src/service/CMakeLists.txt \
  src/service/cutefish-clock-alarms.desktop src/service/org.cutefish.ClockAlarms.service.in \
  tests/CMakeLists.txt tests/logic/alarms/CMakeLists.txt tests/logic/service/CMakeLists.txt \
  tests/logic/stopwatch/CMakeLists.txt tests/logic/store/CMakeLists.txt \
  tests/logic/timers/CMakeLists.txt tests/logic/world/CMakeLists.txt \
  tests/scenarios/alarms/CMakeLists.txt tests/scenarios/stopwatch/CMakeLists.txt \
  tests/scenarios/timers/CMakeLists.txt tests/scenarios/world/CMakeLists.txt \
  tests/layout/alarms/CMakeLists.txt tests/layout/stopwatch/CMakeLists.txt \
  tests/layout/timers/CMakeLists.txt tests/layout/world/CMakeLists.txt; do
  test -s "$WORKDIR/clock/$required" || { echo "Missing upstream file: $required" >&2; exit 1; }
done

grep -F 'project(cutefish-clock VERSION 1.0' "$WORKDIR/clock/CMakeLists.txt"
grep -F 'find_package(CutefishToolkit REQUIRED)' "$WORKDIR/clock/CMakeLists.txt"
grep -F 'add_executable(cutefish-clock-alarms main.cpp)' "$WORKDIR/clock/src/service/CMakeLists.txt"
grep -F 'add_subdirectory(tests)' "$WORKDIR/clock/CMakeLists.txt"
grep -F 'clock_add_test(clock-fit-tests layout' "$WORKDIR/clock/tests/CMakeLists.txt"

# Fedora desktop-entry validation requires vendor extensions to use the X- prefix.
sed -i 's/OnlyShowIn=Cutefish;/OnlyShowIn=X-Cutefish;/' "$WORKDIR/clock/src/service/cutefish-clock-alarms.desktop"

# Keep the Brazilian Portuguese timer completion label inside its fixed card ring.
# "Pronto" is a concise, natural UI translation of "Done".
patch --batch --forward -p1 -d "$WORKDIR/clock" < "$ROOT/packaging/clock/patches/0001-pt-br-done-label-fit.patch"

# The city name is correctly localized by ICU as "São Paulo"; update the
# upstream test's stale ASCII-only expectation rather than changing user data.
patch --batch --forward -p1 -d "$WORKDIR/clock" < "$ROOT/packaging/clock/patches/0002-citydatabase-locale-name.patch"

grep -F 'msgstr "Pronto"' "$WORKDIR/clock/po/pt_BR.po"
grep -F 'database.find("America/Sao_Paulo")->name, "São Paulo"' "$WORKDIR/clock/tests/logic/world/citydatabase_test.cpp"

# Preserve downstream patch texts and their BSD-3-Clause notice in the source archive.
mkdir -p "$WORKDIR/clock/fedora/patches"
cp "$ROOT/packaging/clock/patches/0001-pt-br-done-label-fit.patch" "$WORKDIR/clock/fedora/patches/"
cp "$ROOT/packaging/clock/patches/0002-citydatabase-locale-name.patch" "$WORKDIR/clock/fedora/patches/"
cp "$ROOT/packaging/clock/LICENSE.fedora-patches" "$WORKDIR/clock/"

cat > "$WORKDIR/clock/SOURCE-PINS.txt" <<PINS
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
License: BSD-3-Clause
Applications: cutefish-clock, cutefish-clock-alarms
Tests: upstream logic, scenarios, layout and translated-fit CTest targets
Fedora downstream adjustment: OnlyShowIn=Cutefish; -> OnlyShowIn=X-Cutefish; for desktop-file-utils validation
Downstream patch 0001: shorten the pt_BR timer completion translation from "Concluído" to "Pronto" so it fits the fixed timer-card label area; all layout tests remain enabled
Downstream patch 0002: update the CityDatabase test expectation to ICU's correctly localized English city name "São Paulo" instead of stale ASCII "Sao Paulo"; production city data/logic is unchanged
PINS

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
output="$OUTPUT_DIR/clock-1.0+git20261221125852.1c19161.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner -C "$WORKDIR" -cf - clock | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"
printf 'Repository: %s\nCommit: %s\nArchive: %s\n' "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" > "$OUTPUT_DIR/clock-source-pins.txt"
echo "Created $output"
cat "$OUTPUT_DIR/clock-source-pins.txt"
