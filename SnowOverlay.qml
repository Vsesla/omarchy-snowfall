import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons

// Click-through fullscreen TUI snowfall overlay rendered across all screens.
Item {
  id: root

  property bool active: false
  // Speed presets: "strong", "medium", "weak", "small"
  property string speedPreset: "medium"
  // Amount presets: "many", "medium", "small"
  property string amountPreset: "medium"
  // Direction in degrees: 0 = right, 90 = down, 180 = left, 270 = up
  property real directionDeg: 90

  readonly property real speedPxPerSec: {
    switch (speedPreset) {
      case "strong": return 260
      case "medium": return 150
      case "weak": return 85
      case "small": return 45
      default: return 150
    }
  }

  readonly property int flakeCount: {
    switch (amountPreset) {
      case "many": return 170
      case "medium": return 90
      case "small": return 38
      default: return 90
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: overlayWindow
      required property var modelData

      screen: modelData
      visible: root.active
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "omarchy-snowfall"
      mask: Region {}

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      property var flakes: []
      property real elapsed: 0
      readonly property var glyphs: ["*", "·", "+", "❄", "❅", "❆", "•"]

      function makeFlake(w, h) {
        var layer = Math.random()
        return {
          x: Math.random() * Math.max(1, w),
          y: Math.random() * Math.max(1, h),
          depth: 0.45 + layer * 0.75,
          alpha: 0.35 + layer * 0.6,
          size: Math.round(11 + layer * 8),
          phase: Math.random() * Math.PI * 2,
          swayAmp: 6 + Math.random() * 14,
          glyph: glyphs[Math.floor(Math.random() * glyphs.length)]
        }
      }

      function syncFlakes() {
        var w = overlayWindow.width
        var h = overlayWindow.height
        if (w <= 0 || h <= 0) return

        var target = root.flakeCount
        var list = flakes ? flakes.slice() : []
        while (list.length < target) list.push(makeFlake(w, h))
        if (list.length > target) list.length = target
        flakes = list
      }

      onVisibleChanged: if (visible) syncFlakes()
      onWidthChanged: if (visible) syncFlakes()
      onHeightChanged: if (visible) syncFlakes()

      Connections {
        target: root
        function onFlakeCountChanged() {
          if (overlayWindow.visible) overlayWindow.syncFlakes()
        }
      }

      Timer {
        id: tickTimer
        interval: 33
        repeat: true
        running: root.active && overlayWindow.visible
        onTriggered: {
          var w = overlayWindow.width
          var h = overlayWindow.height
          if (w <= 0 || h <= 0) return
          if (overlayWindow.flakes.length !== root.flakeCount) {
            overlayWindow.syncFlakes()
          }

          var dt = 0.033
          overlayWindow.elapsed += dt
          var rad = root.directionDeg * Math.PI / 180
          var dirX = Math.cos(rad)
          var dirY = Math.sin(rad)
          // Perpendicular vector for gentle TUI flutter
          var perpX = -dirY
          var perpY = dirX
          var baseSpeed = root.speedPxPerSec
          var pad = 24
          var list = overlayWindow.flakes

          for (var i = 0; i < list.length; i++) {
            var f = list[i]
            var v = baseSpeed * f.depth
            var flutter = Math.sin(overlayWindow.elapsed * 1.8 + f.phase) * f.swayAmp * dt
            f.x += dirX * v * dt + perpX * flutter
            f.y += dirY * v * dt + perpY * flutter

            if (f.x < -pad) f.x = w + pad
            else if (f.x > w + pad) f.x = -pad
            if (f.y < -pad) f.y = h + pad
            else if (f.y > h + pad) f.y = -pad
          }
          snowCanvas.requestPaint()
        }
      }

      Canvas {
        id: snowCanvas
        anchors.fill: parent

        onPaint: {
          var ctx = getContext("2d")
          ctx.clearRect(0, 0, width, height)
          if (!root.active) return

          var list = overlayWindow.flakes
          var fg = Commons.Color.foreground
          var family = Style.font.family

          for (var i = 0; i < list.length; i++) {
            var f = list[i]
            ctx.fillStyle = Qt.rgba(fg.r, fg.g, fg.b, f.alpha)
            ctx.font = f.size + "px \"" + family + "\""
            ctx.fillText(f.glyph, f.x, f.y)
          }
        }
      }
    }
  }
}
