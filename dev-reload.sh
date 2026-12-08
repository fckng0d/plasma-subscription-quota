#!/usr/bin/env bash
# Restart plasmashell so it picks up changed QML.
set -euo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}/plasmashell/qmlcache"

if [ "${1:-}" = "--clear-cache" ]; then
    rm -rf "$cache"
    echo "QML cache cleared: $cache"
fi

systemctl --user restart plasma-plasmashell
echo "plasmashell restarted."
