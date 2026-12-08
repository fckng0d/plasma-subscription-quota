#!/usr/bin/env bash
set -euo pipefail

kpackagetool6 --type Plasma/Applet --remove org.subscription.quota

if [ "${1:-}" = "--purge" ]; then
    rm -rf "$HOME/.config/subscription-quota"
    rm -rf "$HOME/.cache/subscription-quota"
    echo "Подключения и кэш удалены."
else
    echo "Подключения и кэш оставлены."
    echo "Для удаления данных: ./uninstall.sh --purge"
fi
