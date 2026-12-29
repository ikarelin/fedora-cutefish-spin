#!/usr/bin/env bash
set -euo pipefail

FEDORA_RELEASE=45
ISO_NAME='Fedora-Everything-netinst-x86_64-45-1.4.iso'
CHECKSUM_NAME='Fedora-Everything-45-1.4-x86_64-CHECKSUM'
BASE_URL="https://download.fedoraproject.org/pub/fedora/linux/releases/${FEDORA_RELEASE}/Everything/x86_64/iso"
WORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.work/iso-input"

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

curl -fL --retry 5 --retry-delay 3 -o "$ISO_NAME" "$BASE_URL/$ISO_NAME"
curl -fL --retry 5 --retry-delay 3 -o "$CHECKSUM_NAME" "$BASE_URL/$CHECKSUM_NAME"
curl -fL --retry 5 --retry-delay 3 -o fedora.gpg https://fedoraproject.org/fedora.gpg

echo 'Verifying Fedora-signed checksum file...'
gpgv --keyring ./fedora.gpg --output - "$CHECKSUM_NAME" | sha256sum --check --ignore-missing

echo 'Verified source ISO SHA-256:'
sha256sum "$ISO_NAME"
