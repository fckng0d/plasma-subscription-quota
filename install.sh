#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE="$DIR/package"

missing=()
for command in kpackagetool6 python3 bash curl jq flock; do
    if ! command -v "$command" >/dev/null 2>&1; then
        missing+=("$command")
    fi
done
if [ "${#missing[@]}" -gt 0 ]; then
    echo "Не хватает команд: ${missing[*]}" >&2
    echo "Установи их и повтори." >&2
    exit 1
fi

if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -q "org.subscription.quota"; then
    kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE"
else
    kpackagetool6 --type Plasma/Applet --install "$PACKAGE"
fi

echo
echo "Виджет установлен: org.subscription.quota"
echo "Добавь его через правый клик по панели -> Добавить виджеты."
echo "Если виджет не появился, перезапусти plasmashell:"
echo "  systemctl --user restart plasma-plasmashell"
