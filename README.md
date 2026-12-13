# TUI Snowfall (`hp_cp3018ua.snowfall`)

A TUI-style desktop snowfall overlay plugin for the **Omarchy** shell (Quickshell / Wayland), featuring a bar widget and interactive controls for speed, density, and fall direction.

## Features

- **Bar Widget**: Quick status indicator in the Omarchy bar.
  - **Left-click**: Open the control popup.
  - **Right-click**: Quickly toggle snowfall on/off.
- **Full-Screen TUI Overlay**: Renders falling snow across the desktop without stealing window focus.
- **Customizable Controls**:
  - **Speed presets**: `strong`, `medium`, `weak`, `small`
  - **Density presets**: `many`, `medium`, `small`
  - **Direction Wheel**: 360° interactive wheel to adjust wind/fall angle (`0°–359°`, default `90°`).
- **Persistent Settings**: Automatically saves preferences to `settings.json`.
- **Localized**: Includes English (`en`), Russian (`ru`), and Ukrainian (`uk`) translations.

## Installation

Install directly with the Omarchy CLI:

```bash
omarchy plugin add https://github.com/Vsesla/omarchy-snowfall.git --enable
```

Or clone manually into your Omarchy plugins directory:

```bash
git clone https://github.com/Vsesla/omarchy-snowfall.git ~/.config/omarchy/plugins/hp_cp3018ua.snowfall
omarchy plugin enable hp_cp3018ua.snowfall
```

## Uninstall

Remove the plugin using the Omarchy CLI:

```bash
omarchy plugin remove hp_cp3018ua.snowfall
```

Or disable it without removing the files:

```bash
omarchy plugin disable hp_cp3018ua.snowfall
```

## Files

- `manifest.json` — Omarchy plugin manifest (`bar-widget`)
- `BarWidget.qml` — Bar button, popup card, and settings persistence
- `SnowOverlay.qml` — Full-screen snowfall `Canvas` renderer
- `DirectionWheel.qml` — Interactive 360° wind direction selector
- `i18n/` — Localization files (`en.json`, `ru.json`, `uk.json`)

## License

MIT
