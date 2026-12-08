#!/usr/bin/env bash
# Extract translatable QML strings and merge them into po/ru.po.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
pot="$root/po/template.pot"
po="$root/po/ru.po"

for tool in xgettext msgmerge msgattrib msgfmt python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Missing command: $tool" >&2
        exit 1
    fi
done

cd "$root"

xgettext \
    --from-code=UTF-8 \
    --language=JavaScript \
    --package-name=plasma-subscription-quota \
    --msgid-bugs-address=https://github.com/fckng0d/plasma-subscription-quota/issues \
    --copyright-holder="Subscription Quota contributors" \
    --keyword=tr:1 \
    --keyword=trf:1 \
    --keyword=tr:1,2c \
    --keyword=i18n:1 \
    --keyword=i18nc:1c,2 \
    --keyword=i18np:1,2 \
    --keyword=i18ncp:1c,2,3 \
    -o "$pot" \
    package/contents/ui/*.qml \
    package/contents/config/*.qml

msgmerge --update --backup=none "$po" "$pot"
msgattrib --no-obsolete -o "$po.tmp" "$po"
mv "$po.tmp" "$po"
"$root/build-translations.sh"
echo "Translations updated."
