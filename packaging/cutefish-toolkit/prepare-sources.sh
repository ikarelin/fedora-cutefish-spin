#!/usr/bin/env bash
set -Eeuo pipefail

# Produce the complete, network-prepared source archive consumed by rpmbuild.
# The resulting RPM build itself must run without network access.
ROOT="$(git rev-parse --show-toplevel)"
ROOT="$(realpath -e "$ROOT")"
WORKDIR="${ROOT}/.work/cutefish-toolkit-source"
OUTPUT_DIR="${1:-${ROOT}/artifacts/sources}"

TOOLKIT_URL="https://github.com/cutefishos/cutefish-toolkit.git"
TOOLKIT_COMMIT="6c8e76b97a6916f22db1ad47e849cb8795d8ec56"
SKIA_REVISION="9512aca3e71f1f5b9d8148e3936b43e7213d3c91"
GN_REVISION="b2afae122eeb6ce09c52d63f67dc53fc517dbdc8"
GN_SHA256="8fa12442a4d0fc4d754e89ec732aa015cdaf8d4bcbbedf68468c652531ea482c"

# Destructive cleanup is restricted to this exact repository-owned work path.
mkdir -p "${ROOT}/.work"
if [[ -L "$WORKDIR" ]]; then
    echo "Refusing symlink work directory: $WORKDIR" >&2
    exit 1
fi
if [[ "$(realpath -m "$WORKDIR")" != "${ROOT}/.work/cutefish-toolkit-source" ]]; then
    echo "Refusing unexpected work directory: $WORKDIR" >&2
    exit 1
fi
rm -rf -- "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"

git clone --filter=blob:none --no-checkout "$TOOLKIT_URL" "$WORKDIR/toolkit"
git -C "$WORKDIR/toolkit" checkout --quiet --detach "$TOOLKIT_COMMIT"

# Apply the reviewed downstream COLRv1 positioned-glyph API patch to this exact upstream pin.
patch --fuzz=0 --directory="$WORKDIR/toolkit" -p1 < "$ROOT/packaging/cutefish-toolkit/patches/0001-render-positioned-font-glyphs.patch"
install -m 0644 "$ROOT/packaging/cutefish-toolkit/LICENSE.fedora-patch" "$WORKDIR/toolkit/LICENSE.fedora-patch"
install -Dpm0644 "$ROOT/packaging/cutefish-toolkit/LICENSE.gn" "$WORKDIR/toolkit/third_party/gn/LICENSE"
grep -F "renderPositionedFontGlyphs" "$WORKDIR/toolkit/src/ui/font_file.h"

# Upstream script checks out the pinned Skia revision and fetches the pinned GN.
"$WORKDIR/toolkit/scripts/fetch-skia.sh"

actual_toolkit="$(git -C "$WORKDIR/toolkit" rev-parse HEAD)"
actual_skia="$(git -C "$WORKDIR/toolkit/third_party/skia" rev-parse HEAD)"
test "$actual_toolkit" = "$TOOLKIT_COMMIT"
test "$actual_skia" = "$SKIA_REVISION"
test -x "$WORKDIR/toolkit/third_party/skia/bin/gn"
test -x "$WORKDIR/toolkit/third_party/skia/third_party/gn/gn"

gn_sha256="$(sha256sum "$WORKDIR/toolkit/third_party/skia/bin/gn" | awk '{print $1}')"
test "$gn_sha256" = "$GN_SHA256" || { echo "Pinned GN SHA-256 mismatch" >&2; exit 1; }
gn_version="$("$WORKDIR/toolkit/third_party/skia/bin/gn" --version)"

cat > "$WORKDIR/toolkit/SOURCE-PINS.txt" <<PINS
Cutefish Toolkit source bundle
Toolkit commit: $TOOLKIT_COMMIT
Skia commit: $SKIA_REVISION
GN CIPD git revision: $GN_REVISION
GN executable SHA-256: $gn_sha256
GN version: $gn_version
Downstream patch: 0001-render-positioned-font-glyphs.patch
PINS

# Git metadata is not needed by the build and would make the archive larger.
find "$WORKDIR/toolkit" -type d -name .git -prune -exec rm -rf {} +

SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
archive="$OUTPUT_DIR/cutefish-toolkit-1.0+git20261227104552.6c8e76b.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
    --owner=0 --group=0 --numeric-owner \
    -C "$WORKDIR" -cf - toolkit | gzip -n > "$archive"

sha256sum "$archive" > "$archive.sha256"
printf 'Toolkit commit: %s\nSkia commit: %s\nGN revision: %s\nGN SHA-256: %s\nGN version: %s\n' \
    "$actual_toolkit" "$actual_skia" "$GN_REVISION" "$gn_sha256" "$gn_version" \
    > "$OUTPUT_DIR/source-pins.txt"

echo "Created $archive"
cat "$OUTPUT_DIR/source-pins.txt"
