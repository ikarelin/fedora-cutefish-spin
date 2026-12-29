#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/disk-utility-source}"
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
UPSTREAM_URL="https://github.com/cutefishos/disk-utility"
UPSTREAM_COMMIT="130a2a8ef0c216615308adfc87f0f5a53c25986a"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 "$ARCHIVE_URL" -o "$WORKDIR/upstream.tar.gz"
test -s "$WORKDIR/upstream.tar.gz"
mkdir -p "$WORKDIR/disk-utility"
tar -xzf "$WORKDIR/upstream.tar.gz" --strip-components=1 -C "$WORKDIR/disk-utility"

for required in CMakeLists.txt LICENSE README.md cutefish-disk-utility.desktop \
  cmake/EmbedIcons.cmake src/main.cpp src/actions.cpp src/application.cpp \
  src/dialogs/erase_plan.cpp src/dialogs/partition_plan.cpp src/dialogs/plan_runner.cpp \
  src/dialogs/volume_format.cpp src/images/copy.cpp src/images/transfer.cpp \
  src/udisks/bus.cpp src/udisks/operations.cpp src/udisks/smart.cpp \
  tests/CMakeLists.txt tests/fake/fake_udisks.cpp \
  tests/logic/actions_test.cpp tests/logic/erase_plan_test.cpp \
  tests/logic/partition_plan_test.cpp tests/logic/operations_test.cpp \
  tests/scenarios/safety_test.cpp tests/scenarios/erase_test.cpp \
  tests/scenarios/partition_test.cpp tests/layout/layout_test.cpp \
  tests/layout/scroll_test.cpp; do
  test -s "$WORKDIR/disk-utility/$required" || { echo "Missing upstream file: $required" >&2; exit 1; }
done

grep -F 'project(cutefish-disk-utility VERSION 1.0' "$WORKDIR/disk-utility/CMakeLists.txt"
grep -F 'find_package(CutefishToolkit REQUIRED)' "$WORKDIR/disk-utility/CMakeLists.txt"
grep -F 'add_subdirectory(tests)' "$WORKDIR/disk-utility/CMakeLists.txt"
grep -F 'dbus-run-session -- ctest --output-on-failure' "$WORKDIR/disk-utility/README.md"
grep -F 'All upstream test suites remain enabled' "$ROOT/packaging/disk-utility/README.md"

cat > "$WORKDIR/disk-utility/SOURCE-PINS.txt" <<PINS
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
License: BSD-3-Clause
Application: cutefish-disk-utility
Build: CMake, Ninja, C++20
Runtime service: UDisks2
Tests: upstream logic, scenario and layout CTest suites; all enabled
PINS

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
output="$OUTPUT_DIR/disk-utility-1.0+git20261221114139.130a2a8.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner -C "$WORKDIR" -cf - disk-utility | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"
printf 'Repository: %s\nCommit: %s\nArchive: %s\n' "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" > "$OUTPUT_DIR/disk-utility-source-pins.txt"
echo "Created $output"
cat "$OUTPUT_DIR/disk-utility-source-pins.txt"
