# Contributing

## Development

Requirements: KDE Plasma 6, Python 3.9+, `bash`, `curl`, `jq`, `flock`.
For translation builds you also need gettext (`msgfmt`).

```bash
git clone https://github.com/fckng0d/plasma-subscription-quota.git
cd plasma-subscription-quota
./install.sh
```

After changing QML, restart `plasmashell`:

```bash
./dev-reload.sh
```

If QML changes still do not appear:

```bash
./dev-reload.sh --clear-cache
```

## Checks

```bash
qmllint package/contents/ui/*.qml
./build-translations.sh
./build-plasmoid.sh
```

The CI workflow also validates `metadata.json`, `main.xml`, Python and shell
syntax, and the generated translation table.

## Translations

Add new UI strings with `tr("...")` or `trf("...", value)`, then run:

```bash
./update-translations.sh
```

This extracts strings into `po/template.pot` and merges them into `po/ru.po`.
Fill in the new `msgstr` entries in `po/ru.po`, then rebuild the binary catalog
and the JS table:

```bash
./build-translations.sh
```

Do not edit `package/contents/ui/translations-ru.js` by hand.

## Commits

Keep commit messages short and imperative, for example:

```text
Add icon mode and auto-refresh
Localize script errors
```

Keep unrelated changes in separate commits.

## Pull requests

- Keep changes focused.
- Do not commit credentials, tokens or `connections.json`.
- Test the widget in Plasma 6 before opening a pull request.

## License

By contributing you agree that your changes are distributed under the MIT
license in `LICENSE`.
