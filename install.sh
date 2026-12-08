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
    echo "Missing commands: ${missing[*]}" >&2
    echo "Install them and try again." >&2
    exit 1
fi

if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -q "org.subscription.quota"; then
    kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE"
else
    kpackagetool6 --type Plasma/Applet --install "$PACKAGE"
fi

echo
echo "Widget installed: org.subscription.quota"
echo "Add it from the panel context menu -> Add Widgets."
echo "If Plasma does not see it, restart plasmashell:"
echo "  systemctl --user restart plasma-plasmashell"
