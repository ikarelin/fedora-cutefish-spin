#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$ROOT_DIR/.work"
errors=0

# pgrep -f also sees command lines of this script's own ancestors. Exclude
# that process chain so a caller that mentions an LMC command in its wrapper
# text cannot make the preflight report itself as an active build.
ancestor_pids=" "
pid="$$"
while [[ "$pid" -gt 1 ]]; do
    ancestor_pids+="$pid "
    pid="$(ps -o ppid= -p "$pid" | tr -d ' ')"
    [[ -n "$pid" ]] || break
done

for process_pattern in '[l]ivemedia-creator' '[m]ksquashfs'; do
    matches="$(pgrep -af "$process_pattern" | while IFS= read -r line; do
        process_pid="${line%% *}"
        case "$ancestor_pids" in
            *" $process_pid "*) continue ;;
        esac
        printf '%s\n' "$line"
    done || true)"
    if [[ -n "$matches" ]]; then
        printf 'ERROR: build process is still running:\n%s\n' "$matches" >&2
        errors=1
    fi
done

stale_mounts="$(findmnt -rn -o TARGET | awk -v prefix="$WORK_DIR/lmc-tmp-" 'index($0, prefix) == 1')"
if [[ -n "$stale_mounts" ]]; then
    printf 'ERROR: LMC temporary mount(s) are still active:\n%s\n' "$stale_mounts" >&2
    errors=1
fi

# Include result images, temporary LMC trees (including interrupted resume
# workdirs), and preserved diagnostic copies. Any attached loop is a hard stop,
# even when no mountpoint is currently visible.
stale_loops="$(losetup -a | grep -E "$WORK_DIR/(lmc-results-|lmc-tmp-|diagnostics/)" || true)"
if [[ -n "$stale_loops" ]]; then
    printf 'ERROR: loop device(s) still reference project disk image(s):\n%s\n' "$stale_loops" >&2
    errors=1
fi

if [[ "$errors" -ne 0 ]]; then
    cat >&2 <<'MESSAGE'
Refusing to start or continue an ISO build. Do not detach loop devices blindly.
First identify the exact mountpoint, unmount it, remove its device-mapper mapping,
then detach its loop device. Never mount the same EXT4 image read-write twice.
See docs/iso/incident-2026-12-27-ext4-dual-mount.md.
MESSAGE
    exit 1
fi

printf 'ISO build state is clean: no active LMC/SquashFS process, LMC temp mount, or project-image loop device.\n'
