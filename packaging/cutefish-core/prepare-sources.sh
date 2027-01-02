#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)"
WORKDIR="${1:-${ROOT}/.work/cutefish-core-source}"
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

UPSTREAM_URL="https://github.com/cutefishos/cutefish-core"
UPSTREAM_COMMIT="5db7496e881c5856eef68b04cd3fad52613eb035"
ARCHIVE_URL="${UPSTREAM_URL}/archive/${UPSTREAM_COMMIT}.tar.gz"

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"

archive="$WORKDIR/upstream.tar.gz"
curl --fail --location --silent --show-error --retry 5 --retry-delay 5 \
  "$ARCHIVE_URL" -o "$archive"
test -s "$archive"

root="$(tar -tzf "$archive" | sed -n '1{s,/.*,,p}')"
test -n "$root"
mkdir -p "$WORKDIR/core"
tar -xzf "$archive" --strip-components=1 -C "$WORKDIR/core"

# Validate paths against the pinned upstream tree. The screen recorder is
# located at the repository root, not under cutefish-services/.
for required in \
  CMakeLists.txt \
  LICENSE \
  screenrecorder/CMakeLists.txt \
  session/cutefish-wayland-session; do
  if [[ ! -s "$WORKDIR/core/$required" ]]; then
    echo "ERROR: required upstream source file is missing: $required" >&2
    exit 1
  fi
done

cat > "$WORKDIR/core/SOURCE-PINS.txt" <<PINS
Cutefish Core source bundle
Repository: $UPSTREAM_URL
Commit: $UPSTREAM_COMMIT
Archive: $ARCHIVE_URL
PINS

# The upstream archive has no .git metadata; create a normalized, deterministic
# source tarball suitable for a source-complete SRPM and offline rebuild.
SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
output="$OUTPUT_DIR/cutefish-core-1.0+git20261227150122.5db7496.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
  --owner=0 --group=0 --numeric-owner \
  -C "$WORKDIR" -cf - core | gzip -n > "$output"
actual_sha256="$(sha256sum "$output" | awk '{print $1}')"
expected_sha256="29fbc1fdde4e13a9fbaf25718d29e7fae8aed1447e6cc7245d2fffc111019a7a"
if [[ "$actual_sha256" != "$expected_sha256" ]]; then
  echo "ERROR: normalized Source0 SHA-256 mismatch: $actual_sha256" >&2
  exit 1
fi
printf '%s  %s\\n' "$actual_sha256" "$(basename "$output")" > "$output.sha256"

printf 'Repository: %s\\nCommit: %s\\nArchive: %s\\n' \
  "$UPSTREAM_URL" "$UPSTREAM_COMMIT" "$ARCHIVE_URL" \
  > "$OUTPUT_DIR/cutefish-core-source-pins.txt"

echo "Created $output"
cat "$OUTPUT_DIR/cutefish-core-source-pins.txt"
