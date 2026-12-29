#!/usr/bin/env bash
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$ROOT_DIR/.work"
mkdir -p "$WORK_DIR"

# Serialize every build started through this entry point. The descriptor stays
# open in livemedia-creator, so the lock remains held for the whole build.
exec 9>"$WORK_DIR/lmc-build.lock"
if ! flock -n 9; then
    echo "Another Fedora Cutefish ISO build holds $WORK_DIR/lmc-build.lock" >&2
    exit 1
fi
"$ROOT_DIR/iso/check-build-state.sh"

SOURCE_ISO="$ROOT_DIR/.work/iso-input/Fedora-Everything-netinst-x86_64-45-1.4.iso"
KICKSTART="$ROOT_DIR/iso/kickstarts/fedora-cutefish-live.ks"
BUILD_ID="$(date -u +%Y%m%dT%H%M%SZ)"
TMP_DIR="$WORK_DIR/lmc-tmp-$BUILD_ID"
RESULT_DIR="$WORK_DIR/lmc-results-$BUILD_ID"
LOGFILE="$WORK_DIR/lmc-build-$BUILD_ID.log"
EXPECTED_SHA256='42abc36792f91575b2f541db19110cc661864819031e57cd5f5c9ec764ebbddf'

if [[ ! -f "$SOURCE_ISO" ]]; then
    echo "Missing source ISO. Run iso/prepare-source-media.sh first." >&2
    exit 1
fi

printf '%s  %s\n' "$EXPECTED_SHA256" "$SOURCE_ISO" | sha256sum --check
ksvalidator -v F45 "$KICKSTART"
test -c /dev/kvm || { echo '/dev/kvm is unavailable; refusing a non-virtualized build.' >&2; exit 1; }
command -v livemedia-creator >/dev/null

mkdir -p "$TMP_DIR"
if [[ -e "$RESULT_DIR" ]]; then
    echo "Result directory already exists: $RESULT_DIR" >&2
    echo "Move it aside or remove it after reviewing its contents, then retry." >&2
    exit 1
fi

set +e
livemedia-creator \
    --make-iso \
    --iso "$SOURCE_ISO" \
    --ks "$KICKSTART" \
    --tmp "$TMP_DIR" \
    --resultdir "$RESULT_DIR" \
    --logfile "$LOGFILE" \
    --project 'Fedora Cutefish' \
    --releasever 45 \
    --variant Cutefish \
    --volid FEDORA_CUTEFISH_45 \
    --ram 3072 \
    --vcpus 2 \
    --virt-uefi \
    --keep-image \
    --timeout 240

BUILD_RC=$?
set -e

if ! "$ROOT_DIR/iso/check-build-state.sh"; then
    echo "LMC left a process, mount or loop device behind; inspect before retrying." >&2
    exit 1
fi

exit "$BUILD_RC"
