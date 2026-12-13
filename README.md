# TUI Snowfall (`hp_cp3018ua.snowfall`)

Плагин оверлея со снегопадом в стиле TUI для оболочки **Omarchy** (Quickshell / Wayland) с кнопкой на панели и настройками скорости, плотности и направления падения.

## Возможности

- **Виджет на панели:** быстрый индикатор состояния в баре Omarchy.
  - **Левый клик:** открыть всплывающее меню с настройками.
  - **Правый клик:** быстро включить или выключить снегопад.
- **Полноэкранный TUI-оверлей:** рисует падающий снег поверх рабочего стола, не перехватывая фокус окон.
- **Настройки:**
  - **Скорость:** `strong`, `medium`, `weak`, `small`
  - **Плотность:** `many`, `medium`, `small`
  - **Колесо направления:** интерактивный выбор угла падения снега (`0°–359°`, по умолчанию `90°`).
- **Сохранение настроек:** параметры автоматически сохраняются в `settings.json`.
- **Локализация:** поддерживаются русский (`ru`), украинский (`uk`) и английский (`en`) языки.

## Установка

Установите напрямую через Omarchy CLI:

```bash
omarchy plugin add https://github.com/Vsesla/omarchy-snowfall.git --enable
```

Либо клонируйте вручную в папку плагинов Omarchy:

```bash
git clone https://github.com/Vsesla/omarchy-snowfall.git ~/.config/omarchy/plugins/hp_cp3018ua.snowfall
omarchy plugin enable hp_cp3018ua.snowfall
```

## Удаление

Удалить плагин через Omarchy CLI:

```bash
omarchy plugin remove hp_cp3018ua.snowfall
```

Или просто отключить без удаления файлов:

```bash
omarchy plugin disable hp_cp3018ua.snowfall
```

## Структура файлов

- `manifest.json` — манифест плагина Omarchy (`bar-widget`)
- `BarWidget.qml` — кнопка на панели, всплывающее меню и сохранение настроек
- `SnowOverlay.qml` — полноэкранный рендерер снегопада (`Canvas`)
- `DirectionWheel.qml` — интерактивное колесо выбора направления ветра (360°)
- `i18n/` — файлы локализации (`en.json`, `ru.json`, `uk.json`)

## Лицензия

MIT
