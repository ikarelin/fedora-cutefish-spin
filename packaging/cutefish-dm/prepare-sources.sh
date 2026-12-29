#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/cutefish-dm-source}"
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

UPSTREAM_URL="https://github.com/cutefishos/cutefish-dm"
UPSTREAM_COMMIT="4e6adca9208b4ee2a5136ce654fdf9b10a9259ae"
ARCHIVE_URL="https://codeload.github.com/cutefishos/cutefish-dm/tar.gz/${UPSTREAM_COMMIT}"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"

curl --fail --location --retry 5 --retry-all-errors \
  "$ARCHIVE_URL" --output "$WORKDIR/upstream.tar.gz"
test -s "$WORKDIR/upstream.tar.gz"

archive_root="$(tar -tzf "$WORKDIR/upstream.tar.gz" | sed -n '1{s,/.*,,p}')"
test -n "$archive_root"
tar -xzf "$WORKDIR/upstream.tar.gz" -C "$WORKDIR"
mv "$WORKDIR/$archive_root" "$WORKDIR/dm"
SOURCE_DIR="$WORKDIR/dm"

for required in \
  CMakeLists.txt LICENSE README.md \
  common/wire.cpp daemon/main.cpp helper/main.cpp \
  data/cutefish-dm.pam data/cutefish-dm-greeter.pam \
  data/cutefish-dm.service data/cutefish-dm-session; do
  test -s "$SOURCE_DIR/$required" || {
    echo "ERROR: required upstream source file is missing: $required" >&2
    exit 1
  }
done

# Keep the source archive pristine. Fedora adaptation is applied exactly once
# by rpmbuild via Patch0 in cutefish-dm.spec during %prep.
cat > "$SOURCE_DIR/SOURCE-PINS.txt" <<PINS
Cutefish Display Manager source bundle
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
Fedora adaptation: packaging/cutefish-dm/fedora-pam.patch (applied by RPM Patch0)
PINS

SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
output="$OUTPUT_DIR/cutefish-dm-1.0+git20261220124055.4e6adca.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
  --owner=0 --group=0 --numeric-owner \
  -C "$WORKDIR" -cf - dm | gzip -n > "$output"
sha256sum "$output" > "$output.sha256"

printf 'Repository: %s\nCommit: %s\nArchive: %s\n' \
  "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" \
  > "$OUTPUT_DIR/cutefish-dm-source-pins.txt"

echo "Created $output"
cat "$OUTPUT_DIR/cutefish-dm-source-pins.txt"
