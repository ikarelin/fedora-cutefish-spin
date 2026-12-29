#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/cutefish-qt-plugins-source}"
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

UPSTREAM_URL="https://github.com/cutefishos/qt-plugins.git"
UPSTREAM_COMMIT="cd204c6691456d5badbf57ffe03d4f03e7f368cd"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"

git clone --filter=blob:none --no-checkout "$UPSTREAM_URL" "$WORKDIR/qt-plugins"
git -C "$WORKDIR/qt-plugins" checkout --quiet --detach "$UPSTREAM_COMMIT"
actual="$(git -C "$WORKDIR/qt-plugins" rev-parse HEAD)"
test "$actual" = "$UPSTREAM_COMMIT"

SOURCE_DIR="$WORKDIR/qt-plugins"
test -s "$SOURCE_DIR/CMakeLists.txt"
test -s "$SOURCE_DIR/LICENSE"
test -s "$SOURCE_DIR/platformtheme/CMakeLists.txt"
test -s "$SOURCE_DIR/scrolling/CMakeLists.txt"
test -s "$SOURCE_DIR/imageformat/CMakeLists.txt"

cat > "$SOURCE_DIR/SOURCE-PINS.txt" <<PINS
Cutefish Qt Plugins source bundle
Upstream: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
PINS

# The upstream project has no git submodules or network fetches in CMake.
# Remove Git metadata so Source0 is self-contained and deterministic.
rm -rf "$SOURCE_DIR/.git"

SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
archive="$OUTPUT_DIR/cutefish-qt-plugins-1.0+git20261210154534.cd204c6.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
  --owner=0 --group=0 --numeric-owner \
  -C "$WORKDIR" -cf - qt-plugins | gzip -n > "$archive"
sha256sum "$archive" > "$archive.sha256"

printf 'Qt Plugins commit: %s\n' "$actual" > "$OUTPUT_DIR/cutefish-qt-plugins-source-pins.txt"
echo "Created $archive"
cat "$OUTPUT_DIR/cutefish-qt-plugins-source-pins.txt"
