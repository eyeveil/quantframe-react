#!/usr/bin/env bash
set -euo pipefail

export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/quantframe-target}"
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-6}"
export CARGO_INCREMENTAL=0
mkdir -p "$CARGO_TARGET_DIR"

exec 9>"$CARGO_TARGET_DIR/.capped.lock"
flock 9

limit=()
if systemd-run --user --scope -q true 2>/dev/null; then
  limit=(systemd-run --user --scope -q
    -p "MemoryHigh=${QF_MEMORY_HIGH:-6G}" -p "MemoryMax=${QF_MEMORY_MAX:-8G}"
    -p CPUWeight=20 -p IOWeight=20)
fi
exec "${limit[@]}" nice -n 15 cargo "$@"
