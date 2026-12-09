# Subscription Quota for KDE Plasma 6

**English** · [Русский](README.ru.md)

A Plasma 6 panel widget that shows the remaining limits of your subscriptions:
OpenCode and ChatGPT. It supports several quota windows per provider, flexible
panel layouts, font scaling, a separate popup view, an icon-only panel mode and
automatic or manual refresh.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3.svg)](https://kde.org/plasma-desktop/)
[![CI](https://github.com/fckng0d/plasma-subscription-quota/actions/workflows/ci.yml/badge.svg)](https://github.com/fckng0d/plasma-subscription-quota/actions/workflows/ci.yml)

## Features

- Remaining or used quota, reset date and countdown.
- Several quota windows per provider, with custom panel titles.
- Two panel modes: detailed limits or a single status icon.
- Configurable panel layout, bar width, font scales and colors.
- Popup with per-provider update times and reset countdowns.
- Automatic refresh with per-provider intervals, or manual-only mode.
- Optional low-quota and reset notifications, configured per provider.
- Optional per-provider refresh button in the popup.
- Daily consumption chart for each limit, with 7- and 30-day ranges.
- Optional provider icons in the panel, popup, activity window and connection list, with independent position, padding and size settings.
- Adjustable spacing and separator between providers in the panel.
- Interface language: automatic from the system locale, Russian or English.
- Connections are stored separately from the widget settings.

## Requirements

- KDE Plasma 6 and Qt 6.
- Python 3.9 or newer.
- `bash`, `curl`, `jq`, `flock`.
- `nmcli` is optional and used only when NetworkManager is available.
- `notify-send` (libnotify) is optional and used only for desktop notifications.

The widget does not work on Plasma 5.

## Install

```bash
git clone https://github.com/fckng0d/plasma-subscription-quota.git
cd plasma-subscription-quota
./install.sh
```

Then right-click the panel -> Add Widgets -> Subscription Quota.

If Plasma does not see the new widget:

```bash
systemctl --user restart plasma-plasmashell
```

The scripts are bundled inside the widget package, so nothing is copied to
`~/.local/bin`.

## First connection

### OpenCode

Open the widget settings -> Connections -> Add connection -> OpenCode.
You need an `oc_sk_...` key from OpenCode Console.

### ChatGPT

Add connection -> ChatGPT. The widget opens a browser and signs in through
OAuth. The callback listens on `http://localhost:1455` or
`http://localhost:1457`; these ports must be free.

Keys and tokens are stored in:

```text
~/.config/subscription-quota/connections.json
```

The file is created with mode `600` and is never committed.

Cache and widget state:

```text
~/.cache/subscription-quota/
```

## How it works

- `contents/ui/main.qml` is the Plasma widget. It runs external commands through
  `P5Support.DataSource` with the `executable` engine.
- `contents/scripts/subscription-quota-multi` collects data for all connections,
  decides which windows are due for a refresh and returns JSON to the widget.
- `contents/scripts/subscription-quota` requests provider limits, refreshes the
  ChatGPT OAuth token and keeps the cache and error backoff.
- `contents/scripts/subscription-quota-connections` manages the JSON connection
  store.
- `contents/scripts/subscription-quota-chatgpt-login` handles ChatGPT OAuth PKCE
  sign-in through the browser.
- `contents/scripts/subscription-quota-state` writes small state files for QML:
  whether the settings window is open and when data last changed.

Auto-refresh can be disabled in the settings. In that mode the widget makes no
network requests, shows the last cached data and refreshes only when you press
Refresh in the popup.

The widget calls the providers' own endpoints:

- OpenCode: `https://opencode.ai/zen/go/v1/usage`
- ChatGPT: `https://chatgpt.com/backend-api/wham/usage`
- OAuth token refresh: `https://auth.openai.com/oauth/token`

These are the addresses their own clients use. They are not a documented public
API, so their responses can change without notice.

## Security

- Keys and OAuth tokens go only to the provider that issued them, over HTTPS.
  There is no intermediate server and no telemetry.
- `connections.json` uses mode `600` and is replaced atomically. Tokens are
  stored in plain text, not in KWallet or another keyring. Any process running
  as your user can read them.
- The ChatGPT access token and refresh token are not passed on the command line:
  the access token goes in headers on stdin, the refresh token is read from a
  temporary `600` file.
- When you save an OpenCode key in settings, it is passed to a short-lived local
  helper process, so it is briefly visible in that process's arguments.
- ChatGPT sign-in uses PKCE, a random `state` and a localhost-only callback.
- The public OAuth client id belongs to a third-party application; see
  Limitations.

## Language

The interface language is controlled by the `Language` setting:

- `Auto` follows the system locale.
- `Russian` and `English` force the language for the widget and its settings.

All widget labels, panel titles, window names, time units, tooltips and error
messages follow this setting. Provider names and the connection names you enter
yourself are not translated.

Translations live in `po/ru.po`. The build script creates both the `.mo` catalog
and the JS table used by the manual language switch:

```bash
./build-translations.sh
```

The generated files are committed, so a normal install does not need gettext.

## History

The Activity button in the popup opens a separate window with charts for every
limit of every provider, grouped by provider, with 7- and 30-day ranges. The
window uses the same text scale settings as the popup. Pick a provider from the
dropdown to show one provider at a time. Each chart has date labels, burned
percentage bars, reset markers and a partial marker for missing data.

History is stored locally in:

```text
~/.cache/subscription-quota/history/
```

Samples are recorded during normal refreshes. The chart shows percentage points
burned per day. A rolling window can exceed 100% per day when it resets several
times. Quota left unspent when a window resets is not counted as usage. The
provider endpoints expose quota percentages only, so token counts and
API cost are not available.

The provider APIs do not expose historical usage, so the chart starts from the
first recorded sample and cannot be backfilled. With auto-refresh off, new points
appear only when you press Refresh. Long gaps are not spread across days: the
missing burn is not guessed, and affected days are marked as partial.

## Update

```bash
git pull
./install.sh
```

If QML changes do not appear, clear the QML cache and restart Plasma:

```bash
./dev-reload.sh --clear-cache
```

## Uninstall

```bash
./uninstall.sh
```

Remove connections and cache as well:

```bash
./uninstall.sh --purge
```

## Development

Check QML:

```bash
qmllint package/contents/ui/*.qml
```

Restart `plasmashell` after QML changes:

```bash
./dev-reload.sh
```

Install the current checkout:

```bash
./install.sh
```

After adding new UI strings, extract them into the translation template:

```bash
./update-translations.sh
```

Rebuild translations after editing `po/ru.po`:

```bash
./build-translations.sh
```

Structure:

```text
package/
  metadata.json
  contents/
    config/
      config.qml
      main.xml
    icons/
      ProviderIcon-codex.svg
      ProviderIcon-opencode.svg
    locale/
      ru/LC_MESSAGES/plasma_applet_org.subscription.quota.mo
    scripts/
      history_store.py
      subscription-quota
      subscription-quota-history
      subscription-quota-multi
      subscription-quota-connections
      subscription-quota-chatgpt-login
      subscription-quota-state
    ui/
      main.qml
      configGeneral.qml
      TrendChart.qml
      ProviderIconImage.qml
      PanelEntry.qml
      PanelMetric.qml
      PanelBar.qml
      QuotaCard.qml
      NoWheelSpinBox.qml
      NoWheelComboBox.qml
      translations-ru.js
po/
  template.pot
  ru.po
tools/
  build_plasmoid.py
  po_to_js.py
build-plasmoid.sh
build-translations.sh
dev-reload.sh
install.sh
uninstall.sh
update-translations.sh
```

## Limitations

- ChatGPT OAuth uses the public client id of a third-party application. Check
  OpenAI's terms before publishing or redistributing it.
- Provider APIs are undocumented, so they can break when the services change.
- A Plasma panel has a fixed thickness. Tall vertical layouts are scaled down to
  fit.
- Provider names and icons are trademarks of their respective owners and are
  used only to identify the service. The Codex and OpenCode icons are adapted
  from the MIT-licensed codexbar-plasmoid project.

## License

MIT. See `LICENSE`.
