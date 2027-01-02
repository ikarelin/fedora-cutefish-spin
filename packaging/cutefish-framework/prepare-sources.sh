#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(realpath -e "$(git rev-parse --show-toplevel)")"
WORK_PARENT="${ROOT}/.work"
WORKDIR="${WORK_PARENT}/cutefish-framework-source"
OUTPUT_DIR="${1:-${ROOT}/artifacts/sources}"

FRAMEWORK_URL="https://github.com/cutefishos/cutefish-framework.git"
FRAMEWORK_COMMIT="60d51bc5b8f078bdf02e86c9161fa7ba614c00c4"
PDFIUM_URL="https://pdfium.googlesource.com/pdfium"
PDFIUM_BRANCH="chromium/8158"
PDFIUM_REVISION="99da130a26ad610843d041a509efd8ea68cc05b7"
BUILD_REVISION="0c62137b8623a3fab2c6aa5d7c94f719b3aa31f6"
DRAGONBOX_URL="https://github.com/jk-jeon/dragonbox.git"
DRAGONBOX_REVISION="beeeef91cf6fef89a4d4ba5e95d47ca64ccb3a44"
FAST_FLOAT_URL="https://github.com/fastfloat/fast_float.git"
FAST_FLOAT_REVISION="42f254836ee416ffcf2f4e6576260003ac33d48c"
CHROMIUM_GIT="https://chromium.googlesource.com"

# Destructive cleanup is restricted to this exact repository-owned work path.
if [[ -L "$WORK_PARENT" ]]; then
  echo "Refusing symlink work parent: $WORK_PARENT" >&2
  exit 1
fi
mkdir -p "$WORK_PARENT"
if [[ "$(realpath -e "$WORK_PARENT")" != "$WORK_PARENT" ]]; then
  echo "Refusing unexpected work parent: $WORK_PARENT" >&2
  exit 1
fi
if [[ -L "$WORKDIR" ]]; then
  echo "Refusing symlink work directory: $WORKDIR" >&2
  exit 1
fi
if [[ "$(realpath -m "$WORKDIR")" != "$WORKDIR" ]]; then
  echo "Refusing unexpected work directory: $WORKDIR" >&2
  exit 1
fi
rm -rf -- "$WORKDIR"
mkdir -p "$WORKDIR" "$OUTPUT_DIR"
git clone --filter=blob:none --no-checkout "$FRAMEWORK_URL" "$WORKDIR/framework"
git -C "$WORKDIR/framework" checkout --quiet --detach "$FRAMEWORK_COMMIT"

FRAMEWORK_DIR="$WORKDIR/framework"
THIRD_PARTY="$FRAMEWORK_DIR/third_party"
PDFIUM_DIR="$THIRD_PARTY/pdfium"
PDFIUM_DEPS="$THIRD_PARTY/pdfium-deps"

# Reproduce the pinned portion of upstream scripts/fetch-pdfium.sh. PDFium is
# fetched from Gitiles; the two header-only dependencies are cloned from their
# upstream GitHub repositories because Gitiles archive download for fast_float
# currently returns HTTP 404 for the pinned commit.
git clone --filter=blob:none --no-checkout --depth 1 --branch "$PDFIUM_BRANCH" \
  "$PDFIUM_URL" "$PDFIUM_DIR"
git -C "$PDFIUM_DIR" fetch --quiet --filter=blob:none --depth 1 origin "$PDFIUM_REVISION"
git -C "$PDFIUM_DIR" sparse-checkout set --cone constants core fpdfsdk fxjs public \
  third_party/agg23 third_party/bigint third_party/freetype
git -C "$PDFIUM_DIR" checkout --quiet --detach "$PDFIUM_REVISION"
test "$(git -C "$PDFIUM_DIR" rev-parse HEAD)" = "$PDFIUM_REVISION"

mkdir -p "$PDFIUM_DEPS/build"
fetch_chromium_file() {
  local name="$1"
  curl --fail --silent --show-error --retry 5 --retry-delay 10 \
    "$CHROMIUM_GIT/chromium/src/build/+/$BUILD_REVISION/$name?format=TEXT" \
    | base64 -d > "$PDFIUM_DEPS/build/$name"
  test -s "$PDFIUM_DEPS/build/$name"
}
fetch_chromium_file build_config.h
fetch_chromium_file buildflag.h

clone_pinned_headers() {
  local url="$1" revision="$2" destination="$3" header="$4"
  local checkout="$WORKDIR/$(basename "$(dirname "$destination")")-checkout"
  rm -rf "$checkout"
  git clone --filter=blob:none --no-checkout "$url" "$checkout"
  git -C "$checkout" fetch --quiet --filter=blob:none --depth 1 origin "$revision"
  git -C "$checkout" checkout --quiet --detach "$revision"
  test -s "$checkout/$header"
  mkdir -p "$destination"
  cp -a "$checkout/include/." "$destination/"
  printf '%s\n' "$revision" > "$destination/REVISION"
}

clone_pinned_headers "$DRAGONBOX_URL" "$DRAGONBOX_REVISION" \
  "$PDFIUM_DEPS/dragonbox/include" "include/dragonbox/dragonbox.h"
clone_pinned_headers "$FAST_FLOAT_URL" "$FAST_FLOAT_REVISION" \
  "$PDFIUM_DEPS/fast_float/include" "include/fast_float/fast_float.h"

# Preserve notices for all bundled code. FreeType, lcms2, JPEG, zlib, ICU,
# OpenJPEG, Highway and Abseil are linked from Fedora system packages.
LICENSE_DIR="$FRAMEWORK_DIR/LICENSES"
mkdir -p "$LICENSE_DIR"
cp "$FRAMEWORK_DIR/LICENSE" "$LICENSE_DIR/cutefish-framework-BSD-3-Clause.txt"
cp "$PDFIUM_DIR/LICENSE" "$LICENSE_DIR/pdfium-BSD-3-Clause.txt"
cp "$PDFIUM_DIR/third_party/agg23/copying" "$LICENSE_DIR/agg23.txt"
cp "$PDFIUM_DIR/third_party/bigint/LICENSE" "$LICENSE_DIR/bigint-public-domain.txt"
cp "$PDFIUM_DIR/third_party/freetype/FTL.TXT" "$LICENSE_DIR/freetype-FTL.txt"
cp "$WORKDIR/dragonbox-checkout/LICENSE-Apache2-LLVM" "$LICENSE_DIR/dragonbox-Apache2-LLVM.txt"
cp "$WORKDIR/dragonbox-checkout/LICENSE-Boost" "$LICENSE_DIR/dragonbox-Boost-1.0.txt"
cp "$WORKDIR/fast_float-checkout/LICENSE-MIT" "$LICENSE_DIR/fast-float-MIT.txt"

cat > "$FRAMEWORK_DIR/SOURCE-PINS.txt" <<PINS
Cutefish Framework source bundle
Framework commit: $FRAMEWORK_COMMIT
PDFium revision: $PDFIUM_REVISION
Chromium build revision: $BUILD_REVISION
Dragonbox revision: $DRAGONBOX_REVISION
fast_float revision: $FAST_FLOAT_REVISION
PINS

# Confirm every path consumed by pdf/CMakeLists.txt exists before archiving.
test -s "$PDFIUM_DIR/public/fpdfview.h"
test -s "$PDFIUM_DIR/core/fpdfapi/parser/cpdf_parser.cpp"
test -s "$PDFIUM_DIR/third_party/agg23/agg_curves.cpp"
test -s "$PDFIUM_DEPS/build/build_config.h"
test -s "$PDFIUM_DEPS/dragonbox/include/dragonbox/dragonbox.h"
test -s "$PDFIUM_DEPS/fast_float/include/fast_float/fast_float.h"
test -s "$LICENSE_DIR/pdfium-BSD-3-Clause.txt"
test -s "$LICENSE_DIR/freetype-FTL.txt"
test -s "$LICENSE_DIR/dragonbox-Apache2-LLVM.txt"
test -s "$LICENSE_DIR/fast-float-MIT.txt"

actual_framework="$(git -C "$FRAMEWORK_DIR" rev-parse HEAD)"
test "$actual_framework" = "$FRAMEWORK_COMMIT"
find "$FRAMEWORK_DIR" -type d -name .git -prune -exec rm -rf {} +

SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"
export SOURCE_DATE_EPOCH
archive="$OUTPUT_DIR/cutefish-framework-1.0+git20261227180457.60d51bc.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
  --owner=0 --group=0 --numeric-owner \
  -C "$WORKDIR" -cf - framework | gzip -n > "$archive"
sha256sum "$archive" > "$archive.sha256"

printf 'Framework commit: %s\nPDFium revision: %s\nChromium build revision: %s\nDragonbox revision: %s\nfast_float revision: %s\n' \
  "$actual_framework" "$PDFIUM_REVISION" "$BUILD_REVISION" "$DRAGONBOX_REVISION" "$FAST_FLOAT_REVISION" \
  > "$OUTPUT_DIR/cutefish-framework-source-pins.txt"

echo "Created $archive"
cat "$OUTPUT_DIR/cutefish-framework-source-pins.txt"
