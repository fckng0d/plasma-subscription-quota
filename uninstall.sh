#!/usr/bin/env bash
set -euo pipefail

kpackagetool6 --type Plasma/Applet --remove org.subscription.quota

if [ "${1:-}" = "--purge" ]; then
    rm -rf "$HOME/.config/subscription-quota"
    rm -rf "$HOME/.cache/subscription-quota"
    echo "Connections and cache removed."
else
    echo "Connections and cache kept."
    echo "To remove them too: ./uninstall.sh --purge"
fi
