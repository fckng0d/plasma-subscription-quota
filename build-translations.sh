#!/usr/bin/env bash
# Build the Russian .mo catalog and the JS table used by the manual language switch.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
po="$root/po/ru.po"
mo="$root/package/contents/locale/ru/LC_MESSAGES/plasma_applet_org.subscription.quota.mo"
js="$root/package/contents/ui/translations-ru.js"

for tool in msgfmt python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Не хватает команды: $tool" >&2
        exit 1
    fi
done

mkdir -p "$(dirname -- "$mo")"
msgfmt --check -o "$mo" "$po"
python3 "$root/tools/po_to_js.py" "$po" "$js"
echo "Переводы собраны."
