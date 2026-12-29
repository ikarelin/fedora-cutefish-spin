#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/xdg-desktop-portal-cutefish-source}"
OUTPUT_DIR="${2:-${ROOT}/artifacts/sources}"

# Never let a caller-supplied path make this source-preparation script remove
# data outside the repository's dedicated .work directory.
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

UPSTREAM_URL="https://github.com/cutefishos/xdg-desktop-portal-cutefish"
UPSTREAM_COMMIT="00b5828a55b5f103cfbe84dc91ee7011c965b1bb"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
archive="$WORKDIR/upstream.tar.gz"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 "$ARCHIVE_URL" -o "$archive"
test -s "$archive"

mkdir -p "$WORKDIR/xdg-desktop-portal-cutefish"
tar -xzf "$archive" --strip-components=1 -C "$WORKDIR/xdg-desktop-portal-cutefish"

for required in CMakeLists.txt LICENSE README.md src/main.cpp tests/portaltest.h data/cutefish.portal data/cutefish-portals.conf data/org.freedesktop.impl.portal.desktop.cutefish.service.in data/xdg-desktop-portal-cutefish.service.in tests/CMakeLists.txt tests/portal_test.cpp tests/appchooser_test.cpp tests/run_session.sh; do
  test -s "$WORKDIR/xdg-desktop-portal-cutefish/$required" || {
    echo "ERROR: missing required upstream source: $required" >&2
    exit 1
  }
done

cat > "$WORKDIR/xdg-desktop-portal-cutefish/SOURCE-PINS.txt" <<PINS
Cutefish XDG Desktop Portal source bundle
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
License: BSD-3-Clause
Build dependency: cutefish-toolkit (verified Fedora 45 RPM)
PINS

SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
output="$OUTPUT_DIR/xdg-desktop-portal-cutefish-1.0+git20261220120440.00b5828.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner -C "$WORKDIR" -cf - xdg-desktop-portal-cutefish | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"
printf 'Repository: %s\nCommit: %s\nArchive: %s\n' "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" > "$OUTPUT_DIR/xdg-desktop-portal-cutefish-source-pins.txt"
echo "Created $output"
cat "$OUTPUT_DIR/xdg-desktop-portal-cutefish-source-pins.txt"
