#!/usr/bin/env bash
# Build a .plasmoid archive and its SHA-256 checksum in dist/.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec python3 "$root/tools/build_plasmoid.py" "$@"
