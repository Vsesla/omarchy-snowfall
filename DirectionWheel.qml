import QtQuick
import qs.Commons
import qs.Commons as Commons

// Circular direction selector styled like a color wheel.
// 0 deg = right (3 o'clock), 90 deg = down (6 o'clock), 180 deg = left, 270 deg = up.
Item {
  id: root

  property real angleDeg: 90
  property color accentColor: Commons.Color.accent
  property color textColor: Commons.Color.popups.text
  property color borderColor: Commons.Color.popups.border

  signal angleSelected(real deg)

  implicitWidth: Style.space(120)
  implicitHeight: Style.space(120)

  onAngleDegChanged: wheelCanvas.requestPaint()
  onAccentColorChanged: wheelCanvas.requestPaint()
  onTextColorChanged: wheelCanvas.requestPaint()
  onBorderColorChanged: wheelCanvas.requestPaint()

  function updateFromPoint(px, py) {
    var cx = width / 2
    var cy = height / 2
    var dx = px - cx
    var dy = py - cy
    if (dx === 0 && dy === 0) return
    var deg = Math.atan2(dy, dx) * 180 / Math.PI
    if (deg < 0) deg += 360
    root.angleSelected(Math.round(deg))
  }

  Canvas {
    id: wheelCanvas
    anchors.fill: parent
    antialiasing: true

    onPaint: {
      var ctx = getContext("2d")
      var w = width
      var h = height
      if (w <= 0 || h <= 0) return

      ctx.clearRect(0, 0, w, h)

      var cx = w / 2
      var cy = h / 2
      var knobR = Math.max(5, Style.space(6))
      var ringR = Math.min(cx, cy) - knobR - Style.space(4)
      if (ringR <= 10) return

      // Subtle disc fill
      ctx.beginPath()
      ctx.arc(cx, cy, ringR, 0, Math.PI * 2)
      ctx.fillStyle = Qt.rgba(root.textColor.r, root.textColor.g, root.textColor.b, 0.06)
      ctx.fill()

      // Outer ring track
      ctx.beginPath()
      ctx.arc(cx, cy, ringR, 0, Math.PI * 2)
      ctx.lineWidth = Math.max(2, Style.space(2))
      ctx.strokeStyle = Qt.rgba(root.borderColor.r, root.borderColor.g, root.borderColor.b, 0.55)
      ctx.stroke()

      // Crosshair guides
      ctx.beginPath()
      ctx.moveTo(cx - ringR * 0.72, cy)
      ctx.lineTo(cx + ringR * 0.72, cy)
      ctx.moveTo(cx, cy - ringR * 0.72)
      ctx.lineTo(cx, cy + ringR * 0.72)
      ctx.lineWidth = 1
      ctx.strokeStyle = Qt.rgba(root.textColor.r, root.textColor.g, root.textColor.b, 0.14)
      ctx.stroke()

      // 8 compass tick marks around the rim
      for (var i = 0; i < 8; i++) {
        var ta = i * Math.PI / 4
        var inner = ringR - Style.space(i % 2 === 0 ? 6 : 4)
        ctx.beginPath()
        ctx.moveTo(cx + Math.cos(ta) * inner, cy + Math.sin(ta) * inner)
        ctx.lineTo(cx + Math.cos(ta) * ringR, cy + Math.sin(ta) * ringR)
        ctx.lineWidth = i % 2 === 0 ? 1.5 : 1
        ctx.strokeStyle = Qt.rgba(root.textColor.r, root.textColor.g, root.textColor.b, i % 2 === 0 ? 0.45 : 0.25)
        ctx.stroke()
      }

      // Direction vector line from center to knob
      var rad = root.angleDeg * Math.PI / 180
      var kx = cx + Math.cos(rad) * ringR
      var ky = cy + Math.sin(rad) * ringR

      ctx.beginPath()
      ctx.moveTo(cx, cy)
      ctx.lineTo(kx, ky)
      ctx.lineWidth = Math.max(2, Style.space(2))
      ctx.strokeStyle = root.accentColor
      ctx.stroke()

      // Arrowhead near the rim
      var headLen = Style.space(7)
      var tipX = cx + Math.cos(rad) * (ringR - knobR - 1)
      var tipY = cy + Math.sin(rad) * (ringR - knobR - 1)
      ctx.beginPath()
      ctx.moveTo(tipX, tipY)
      ctx.lineTo(tipX - Math.cos(rad - 0.5) * headLen, tipY - Math.sin(rad - 0.5) * headLen)
      ctx.moveTo(tipX, tipY)
      ctx.lineTo(tipX - Math.cos(rad + 0.5) * headLen, tipY - Math.sin(rad + 0.5) * headLen)
      ctx.lineWidth = Math.max(1.5, Style.space(2))
      ctx.strokeStyle = root.accentColor
      ctx.stroke()

      // Center pivot dot
      ctx.beginPath()
      ctx.arc(cx, cy, Math.max(2.5, Style.space(3)), 0, Math.PI * 2)
      ctx.fillStyle = root.textColor
      ctx.fill()

      // Outer selector knob (color-wheel style)
      ctx.beginPath()
      ctx.arc(kx, ky, knobR, 0, Math.PI * 2)
      ctx.fillStyle = root.accentColor
      ctx.fill()
      ctx.lineWidth = Math.max(1.5, Style.space(1.5))
      ctx.strokeStyle = root.textColor
      ctx.stroke()
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onPressed: function(mouse) { root.updateFromPoint(mouse.x, mouse.y) }
    onPositionChanged: function(mouse) {
      if (pressed) root.updateFromPoint(mouse.x, mouse.y)
    }
  }
}
