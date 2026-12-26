#!/usr/bin/env bash
# Run Crumb Shift with Godot 4.7.x. Set GODOT_BIN if Godot is not on PATH.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -z "${GODOT_BIN:-}" ]]; then
  for candidate in godot godot4; do
    if command -v "$candidate" >/dev/null 2>&1; then
      GODOT_BIN="$(command -v "$candidate")"
      break
    fi
  done
fi
if [[ -z "${GODOT_BIN:-}" ]]; then
  for candidate in "$HOME"/programming/godot/Godot_v4.*-stable_linux.x86_64; do
    if [[ -x "$candidate" ]]; then GODOT_BIN="$candidate"; break; fi
  done
fi
if [[ -z "${GODOT_BIN:-}" ]]; then
  echo "Godot 4.7.x not found. Install Godot or set GODOT_BIN=/path/to/godot." >&2
  exit 1
fi
exec "$GODOT_BIN" --rendering-driver opengl3 --path "$here" "$@"
