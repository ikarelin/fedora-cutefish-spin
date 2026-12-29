#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/calculator-source}"
OUTPUT_DIR="${2:-${ROOT}/artifacts/sources}"

# Keep the cleanup target inside the repository's dedicated work directory.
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

UPSTREAM_URL="https://github.com/cutefishos/calculator"
UPSTREAM_COMMIT="64108a808b11a234a04659680d50d75433e0e6fc"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
archive="$WORKDIR/upstream.tar.gz"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 "$ARCHIVE_URL" -o "$archive"
test -s "$archive"
mkdir -p "$WORKDIR/calculator"
tar -xzf "$archive" --strip-components=1 -C "$WORKDIR/calculator"

for required in CMakeLists.txt LICENSE README.md cutefish-calculator.desktop \
    src/main.cpp src/calculator.cpp src/decimal.cpp src/evaluator.cpp \
    src/ui/calculatorwindow.cpp src/ui/keypad.cpp cmake/EmbedIcons.cmake \
    tests/CMakeLists.txt tests/logic/calculator_test.cpp tests/logic/decimal_test.cpp \
    tests/logic/evaluator_test.cpp tests/scenarios/keyboard_test.cpp \
    tests/scenarios/keypad_test.cpp tests/scenarios/menu_test.cpp \
    tests/layout/layout_test.cpp tests/layout/capture.cpp; do
  test -s "$WORKDIR/calculator/$required" || {
    echo "ERROR: missing required upstream source: $required" >&2
    exit 1
  }
done

grep -F 'project(cutefish-calculator VERSION 1.0' "$WORKDIR/calculator/CMakeLists.txt"
grep -F 'find_package(CutefishToolkit REQUIRED)' "$WORKDIR/calculator/CMakeLists.txt"
grep -F 'add_executable(${PROJECT_NAME} src/main.cpp)' "$WORKDIR/calculator/CMakeLists.txt"
grep -F 'add_executable(calculator-logic-tests' "$WORKDIR/calculator/tests/CMakeLists.txt"
grep -F 'add_executable(calculator-scenario-tests' "$WORKDIR/calculator/tests/CMakeLists.txt"
grep -F 'add_executable(calculator-layout-tests' "$WORKDIR/calculator/tests/CMakeLists.txt"
grep -F 'add_executable(calculator-capture' "$WORKDIR/calculator/tests/CMakeLists.txt"
grep -F 'cutefish_add_translations(cutefish-calculator' "$WORKDIR/calculator/CMakeLists.txt"

cat > "$WORKDIR/calculator/SOURCE-PINS.txt" <<PINS
Cutefish Calculator source bundle
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
License: BSD-3-Clause
Build dependencies: accepted Fedora 45 cutefish-toolkit runtime/devel RPMs, CMake, Ninja, GCC, gettext, GoogleTest
Runtime dependencies: cutefish-toolkit and automatically generated ELF requirements
Test dependencies: GoogleTest, Qt offscreen platform
Test targets: calculator-logic-tests, calculator-scenario-tests, calculator-layout-tests
Application: cutefish-calculator
PINS

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
output="$OUTPUT_DIR/calculator-1.0+git20261217075028.64108a8.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner -C "$WORKDIR" -cf - calculator | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"
printf 'Repository: %s\nCommit: %s\nArchive: %s\n' "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" > "$OUTPUT_DIR/calculator-source-pins.txt"
echo "Created $output"
cat "$OUTPUT_DIR/calculator-source-pins.txt"
