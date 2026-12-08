#!/usr/bin/env bash
# Перезапуск plasmashell, чтобы подхватить изменённый QML.
set -euo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}/plasmashell/qmlcache"

if [ "${1:-}" = "--clear-cache" ]; then
    rm -rf "$cache"
    echo "Кэш QML очищен: $cache"
fi

systemctl --user restart plasma-plasmashell
echo "plasmashell перезапущен."
