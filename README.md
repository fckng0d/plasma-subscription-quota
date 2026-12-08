# Subscription Quota для KDE Plasma 6

Виджет для панели Plasma 6, который показывает остаток лимитов подписок:
OpenCode и ChatGPT. Поддерживает несколько окон лимитов на провайдера,
гибкую раскладку панели, настройки шрифтов и отдельный вид окна.

## Что нужно

- KDE Plasma 6, Qt 6.
- Python 3.9+.
- `bash`, `curl`, `jq`.
- `nmcli` опционально, если есть NetworkManager.

Виджет рассчитан на Plasma 6. На Plasma 5 не заработает.

## Установка

```bash
git clone <адрес-репозитория> subscription-quota
cd subscription-quota
./install.sh
```

После установки добавь виджет: правый клик по панели -> «Добавить виджеты»
-> «Лимиты подписок».

Если Plasma не увидела новый виджет:

```bash
systemctl --user restart plasma-plasmashell
```

## Первое подключение

### OpenCode

В настройках виджета: «Подключения» -> «Добавить подключение» -> OpenCode.
Нужен ключ `oc_sk_...` из OpenCode Console.

### ChatGPT

«Добавить подключение» -> ChatGPT. Откроется браузер, вход через OAuth.
Callback слушает `http://localhost:1455` или `http://localhost:1457`.
Эти порты должны быть свободны.

Токены и ключи хранятся в:

```
~/.config/subscription-quota/connections.json
```

Файл создаётся с правами `600`. В репозиторий он не попадает.

Кэш и служебное состояние:

```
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

Скрипты лежат внутри пакета виджета в `contents/scripts` и вызываются через
`python3` или `bash`. Копировать их в `~/.local/bin` не нужно.

Автообновление можно выключить в настройках. Тогда виджет не делает сетевых
запросов, показывает последние данные из кэша, а обновить вручную можно
кнопкой «Обновить» в окне.

Используются неофициальные endpoint'ы:

- OpenCode: `https://opencode.ai/zen/go/v1/usage`
- ChatGPT: `https://chatgpt.com/backend-api/wham/usage`
- OAuth: `https://auth.openai.com/oauth/token`

Они могут измениться без предупреждения.

## Обновление

```bash
git pull
./install.sh
```

Если менялись QML-файлы и изменения не видны:

```bash
rm -rf ~/.cache/plasmashell/qmlcache
systemctl --user restart plasma-plasmashell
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

Быстрый перезапуск `plasmashell` после правок QML:

```bash
./dev-reload.sh
```

Если изменения не подхватились, сбросить кэш QML и перезапустить:

```bash
./dev-reload.sh --clear-cache
```

Установка текущей версии из папки:

```bash
./install.sh
```

Структура:

```
package/
  metadata.json
  contents/
    config/
      config.qml
      main.xml
    scripts/
      subscription-quota
      subscription-quota-multi
      subscription-quota-connections
      subscription-quota-chatgpt-login
      subscription-quota-state
    ui/
      main.qml
      configGeneral.qml
      PanelEntry.qml
      PanelMetric.qml
      PanelBar.qml
      QuotaCard.qml
      NoWheelSpinBox.qml
      NoWheelComboBox.qml
```

## Ограничения

- Интерфейс сейчас на русском. Для публичного релиза стоит добавить `i18n()`
  и переводы.
- ChatGPT OAuth использует публичный client id стороннего приложения.
  Проверь условия использования OpenAI перед публикацией.
- Панель Plasma имеет фиксированную толщину. Если выбрать высокую
  вертикальную раскладку, виджет уменьшает содержимое, чтобы оно поместилось.
- Данные провайдеров неофициальные, поэтому возможны поломки после изменений
  на стороне сервисов.

## Лицензия

MIT. См. `LICENSE`.
