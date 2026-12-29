#!/usr/bin/env bash
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

mapfile -t pids < <(pgrep -f '[l]ivemedia-creator' || true)

if [[ "${#pids[@]}" -eq 0 ]]; then
    echo "No livemedia-creator process found."
    "$(dirname "${BASH_SOURCE[0]}")/check-build-state.sh"
    exit 0
fi

if [[ "${#pids[@]}" -ne 1 ]]; then
    printf 'Refusing to signal multiple livemedia-creator processes: %s\n' "${pids[*]}" >&2
    exit 1
fi

pid="${pids[0]}"
printf 'Sending SIGINT to livemedia-creator PID %s; waiting for its own cleanup.\n' "$pid"
kill -INT "$pid"

for _ in $(seq 1 300); do
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "livemedia-creator exited. Checking for leftover mounts and loop devices."
        "$(dirname "${BASH_SOURCE[0]}")/check-build-state.sh"
        exit 0
    fi
    sleep 2
done

cat >&2 <<'MESSAGE'
livemedia-creator did not exit within 10 minutes. No SIGKILL was sent.
Inspect its logs and mount state manually; do not start another build.
MESSAGE
exit 1
