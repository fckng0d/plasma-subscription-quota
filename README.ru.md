# Subscription Quota для KDE Plasma 6

[English](README.md) · **Русский**

Виджет для панели Plasma 6, который показывает остаток лимитов подписок:
OpenCode и ChatGPT. Поддерживает несколько окон лимитов на провайдера, гибкую
раскладку панели, настройки шрифтов, отдельное окно, режим только со значком и
автоматическое или ручное обновление.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3.svg)](https://kde.org/plasma-desktop/)
[![CI](https://github.com/fckng0d/plasma-subscription-quota/actions/workflows/ci.yml/badge.svg)](https://github.com/fckng0d/plasma-subscription-quota/actions/workflows/ci.yml)

## Возможности

- Остаток или использованное значение, дата сброса и обратный отсчёт.
- Несколько окон лимитов на провайдера, свои подписи в панели.
- Два режима панели: подробные лимиты или один значок статуса.
- Настройка раскладки, ширины шкалы, шрифтов и цветов.
- Окно с временем обновления и сбросом по каждому провайдеру.
- Автообновление с интервалом для каждого провайдера или только ручное.
- Уведомления о низком лимите и сбросе, настраиваются для каждого провайдера.
- Кнопка обновления у каждого провайдера в окне, опционально.
- Иконки провайдеров в панели, окне, списке подключений и окне активности, с отдельными положением, отступом и размером.
- Настройка отступа и линии между провайдерами в панели.
- Язык интерфейса: автоматически из системы, русский или английский.
- Подключения хранятся отдельно от настроек виджета.

## Что нужно

- KDE Plasma 6 и Qt 6.
- Python 3.9 или новее.
- `bash`, `curl`, `jq`, `flock`.
- `nmcli` опционально, если есть NetworkManager.
- `notify-send` (libnotify) опционально, только для уведомлений.

На Plasma 5 виджет не работает.

## Установка

```bash
git clone https://github.com/fckng0d/plasma-subscription-quota.git
cd plasma-subscription-quota
./install.sh
```

После установки: правый клик по панели -> «Добавить виджеты» ->
«Subscription Quota».

Если Plasma не увидела новый виджет:

```bash
systemctl --user restart plasma-plasmashell
```

Скрипты лежат внутри пакета виджета, копировать их в `~/.local/bin` не нужно.

## Первое подключение

### OpenCode

В настройках виджета: «Подключения» -> «Добавить подключение» -> OpenCode.
Нужен ключ `oc_sk_...` из OpenCode Console.

### ChatGPT

«Добавить подключение» -> ChatGPT. Откроется браузер, вход через OAuth.
Callback слушает `http://localhost:1455` или `http://localhost:1457`.
Эти порты должны быть свободны.

Ключи и токены хранятся в:

```text
~/.config/subscription-quota/connections.json
```

Файл создаётся с правами `600` и не попадает в репозиторий.

Кэш и служебное состояние:

```text
~/.cache/subscription-quota/
```

## Как это работает

- `contents/ui/main.qml` - сам виджет Plasma. Запускает внешние команды через
  `P5Support.DataSource` с движком `executable`.
- `contents/scripts/subscription-quota-multi` - собирает данные по всем
  подключениям, решает, какие окна пора обновить, отдаёт JSON виджету.
- `contents/scripts/subscription-quota` - запрашивает лимиты у провайдера,
  обновляет OAuth-токен ChatGPT, ведёт кэш и паузы после ошибок.
- `contents/scripts/subscription-quota-connections` - управляет JSON-хранилищем
  подключений.
- `contents/scripts/subscription-quota-chatgpt-login` - вход ChatGPT через
  браузер и OAuth PKCE.
- `contents/scripts/subscription-quota-state` - служебные файлы состояния
  для QML: открыто ли окно настроек, когда последний раз менялись данные.

Автообновление можно выключить в настройках. Тогда виджет не делает сетевых
запросов, показывает последние данные из кэша, а обновить вручную можно
кнопкой «Обновить» в окне.

Используются неофициальные endpoint'ы:

- OpenCode: `https://opencode.ai/zen/go/v1/usage`
- ChatGPT: `https://chatgpt.com/backend-api/wham/usage`
- OAuth: `https://auth.openai.com/oauth/token`

Они могут измениться без предупреждения.

## Язык

Язык интерфейса задаётся настройкой «Язык»:

- `Авто` - язык из системной локали.
- `Русский` и `English` - принудительный язык для виджета и настроек.

Все подписи виджета, панели, окна, названия лимитов, единицы времени,
подсказки и сообщения об ошибках следуют этой настройке. Названия провайдеров
и имена подключений, которые ты ввёл сам, не переводятся.

Переводы лежат в `po/ru.po`. Скрипт сборки создаёт и `.mo`, и JS-таблицу для
ручного переключения языка:

```bash
./build-translations.sh
```

Собранные файлы лежат в репозитории, поэтому для обычной установки gettext
не нужен.

## История

Кнопка «Активность» открывает отдельное окно с графиками для всех лимитов
всех провайдеров, сгруппированными по провайдерам, с диапазоном 7 или 30 дней.
Размеры текста в окне берутся из настроек окна. Провайдер выбирается из
выпадающего списка, показывается один за раз. На каждом графике есть даты,
столбцы сожжённых процентов, метки сбросов и пометка неполных данных.

История хранится локально:

```text
~/.cache/subscription-quota/history/
```

Замеры пишутся во время обычных обновлений. График показывает, сколько
процентов лимита сожжено за день. Скользящее окно может дать больше 100% в
день, если сбрасывалось несколько раз. Endpoint'ы провайдеров отдают только
проценты, поэтому числа токенов и стоимость API недоступны.

API провайдеров не отдают историю, поэтому график начинается с первого замера
и заполнить его задним числом нельзя. Если автообновление выключено, новые
точки появляются только по кнопке «Обновить». Длинные пропуски не размазываются
по дням: неизвестный расход не выдумывается, а дни помечаются как неполные.

## Обновление

```bash
git pull
./install.sh
```

Если изменения QML не видны, очисти кэш и перезапусти Plasma:

```bash
./dev-reload.sh --clear-cache
```

## Удаление

```bash
./uninstall.sh
```

Удалить ещё подключения и кэш:

```bash
./uninstall.sh --purge
```

## Разработка

Проверка QML:

```bash
qmllint package/contents/ui/*.qml
```

Перезапуск `plasmashell` после правок QML:

```bash
./dev-reload.sh
```

Установка текущей версии из папки:

```bash
./install.sh
```

После добавления новых подписей извлеки их в шаблон перевода:

```bash
./update-translations.sh
```

Пересборка переводов после изменения `po/ru.po`:

```bash
./build-translations.sh
```

Структура:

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

## Ограничения

- ChatGPT OAuth использует публичный client id стороннего приложения.
  Проверь условия использования OpenAI перед публикацией.
- API провайдеров неофициальные, поэтому возможны поломки после изменений
  на стороне сервисов.
- Панель Plasma имеет фиксированную толщину. Высокие вертикальные раскладки
  уменьшаются, чтобы поместиться.
- Названия и иконки провайдеров принадлежат их владельцам и используются
  только для обозначения сервиса. Иконки Codex и OpenCode адаптированы из
  проекта codexbar-plasmoid под лицензией MIT.

## Лицензия

MIT. См. `LICENSE`.
