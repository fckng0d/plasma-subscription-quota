# Changelog

## 1.3.0

- Added Russian and English interfaces with automatic or manual language selection.
- Added icon-only panel mode.
- Added an auto-refresh switch with a cached offline view.
- Added optional per-provider low-quota and reset notifications.
- Added an optional per-provider refresh button.
- Added a separate activity window with charts for every provider limit, dates, reset markers and 7/30-day ranges.
- Added provider icons with independent panel position, padding, size toggles, provider spacing and separator settings.
- Changed history to per-sample deltas so long gaps are marked partial instead of spread across days.
- Added direct OpenCode key replacement in settings.
- Added `update-translations.sh` and `po/template.pot`.
- Added a manual-refresh history hint.
- Added reproducible `.plasmoid` packaging and `dev-reload.sh`.
- Fixed the panel fit scale binding loop.
- Fixed error backoff so only authentication errors stop polling until manual refresh.
