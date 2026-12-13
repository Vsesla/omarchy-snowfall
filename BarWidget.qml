import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "hp_cp3018ua.snowfall"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property bool snowEnabled: true
  property string speedPreset: "medium"
  property string amountPreset: "medium"
  property real directionDeg: 90
  property bool settingsLoaded: false

  function close() {
    popupOpen = false
  }

  function scheduleSave() {
    if (root.settingsLoaded) saveTimer.restart()
  }

  function flushSettings() {
    saveTimer.stop()
    settingsFile.setText(JSON.stringify({
      snowEnabled: root.snowEnabled,
      speedPreset: root.speedPreset,
      amountPreset: root.amountPreset,
      directionDeg: Math.round(root.directionDeg)
    }, null, 2) + "\n")
  }

  function loadSettings() {
    var raw = settingsFile.text()
    var valid = false
    if (raw && raw.trim().length > 0) {
      try {
        var data = JSON.parse(raw)
        if (data && typeof data === "object") {
          if (typeof data.snowEnabled === "boolean")
            root.snowEnabled = data.snowEnabled
          if (["strong", "medium", "weak", "small"].indexOf(data.speedPreset) !== -1)
            root.speedPreset = data.speedPreset
          if (["many", "medium", "small"].indexOf(data.amountPreset) !== -1)
            root.amountPreset = data.amountPreset
          if (typeof data.directionDeg === "number" && isFinite(data.directionDeg))
            root.directionDeg = ((data.directionDeg % 360) + 360) % 360
          valid = true
        }
      } catch (e) {}
    }
    root.settingsLoaded = true
    if (!valid) flushSettings()
  }

  onSnowEnabledChanged: scheduleSave()
  onSpeedPresetChanged: scheduleSave()
  onAmountPresetChanged: scheduleSave()
  onDirectionDegChanged: scheduleSave()

  Component.onCompleted: loadSettings()
  Component.onDestruction: if (saveTimer.running) flushSettings()

  FileView {
    id: settingsFile
    path: Qt.resolvedUrl("settings.json").toString().replace(/^file:\/\//, "")
    blockLoading: true
    atomicWrites: true
    printErrors: false
  }

  Timer {
    id: saveTimer
    interval: 200
    onTriggered: root.flushSettings()
  }

  Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰒷"
    active: root.snowEnabled
    tooltipText: root.snowEnabled ? strings.t("tooltip.on") : strings.t("tooltip.off")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        root.snowEnabled = !root.snowEnabled
      } else {
        root.popupOpen = !root.popupOpen
      }
    }
  }

  SnowOverlay {
    active: root.snowEnabled
    speedPreset: root.speedPreset
    amountPreset: root.amountPreset
    directionDeg: root.directionDeg
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Math.max(Style.space(320), column.implicitWidth))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: Math.max(Style.space(300), speedGroup.implicitWidth, amountGroup.implicitWidth)
      spacing: Style.space(12)

      // Category 1: On / Off
      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          width: parent.width - snowSwitch.width - parent.spacing
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: strings.t("toggle.label")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
          elide: Text.ElideRight
        }

        ToggleSwitch {
          id: snowSwitch
          anchors.verticalCenter: parent.verticalCenter
          checked: root.snowEnabled
          onToggled: root.snowEnabled = !root.snowEnabled
        }
      }

      PanelSeparator {
        width: parent.width
      }

      // Category 2: Fall speed (large -> small, all buttons in a row)
      Column {
        width: parent.width
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          text: strings.t("speed.label")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
          font.bold: true
          opacity: 0.85
        }

        ButtonGroup {
          id: speedGroup
          value: root.speedPreset
          foreground: Commons.Color.popups.text
          background: Commons.Color.popups.background
          accent: Commons.Color.accent
          fontSize: Style.font.bodySmall
          focusable: false
          spacing: Style.space(6)
          options: [
            { value: "strong", label: strings.t("speed.strong") },
            { value: "medium", label: strings.t("speed.medium") },
            { value: "weak", label: strings.t("speed.weak") },
            { value: "small", label: strings.t("speed.small") }
          ]
          onChanged: function(val) { root.speedPreset = val }
        }
      }

      // Category 3: Snow amount (large -> small, all buttons in a row)
      Column {
        width: parent.width
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          text: strings.t("amount.label")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
          font.bold: true
          opacity: 0.85
        }

        ButtonGroup {
          id: amountGroup
          value: root.amountPreset
          foreground: Commons.Color.popups.text
          background: Commons.Color.popups.background
          accent: Commons.Color.accent
          fontSize: Style.font.bodySmall
          focusable: false
          spacing: Style.space(6)
          options: [
            { value: "many", label: strings.t("amount.many") },
            { value: "medium", label: strings.t("amount.medium") },
            { value: "small", label: strings.t("amount.small") }
          ]
          onChanged: function(val) { root.amountPreset = val }
        }
      }

      // Category 4: Snow direction (color-wheel style picker)
      Column {
        width: parent.width
        spacing: Style.space(8)

        Row {
          width: parent.width
          spacing: Style.space(8)

          Text {
            width: parent.width - angleReadout.implicitWidth - parent.spacing
            textFormat: Text.PlainText
            text: strings.t("direction.label")
            color: Commons.Color.popups.text
            font.family: Style.font.family
            font.pixelSize: Style.font.bodySmall
            font.bold: true
            opacity: 0.85
            elide: Text.ElideRight
          }

          Text {
            id: angleReadout
            textFormat: Text.PlainText
            text: Commons.I18n.formatNumber(Math.round(root.directionDeg)) + "°"
            color: Commons.Color.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.bodySmall
            font.bold: true
          }
        }

        DirectionWheel {
          anchors.horizontalCenter: parent.horizontalCenter
          angleDeg: root.directionDeg
          accentColor: Commons.Color.accent
          textColor: Commons.Color.popups.text
          borderColor: Commons.Color.popups.border
          onAngleSelected: function(deg) { root.directionDeg = deg }
        }
      }
    }
  }
}
