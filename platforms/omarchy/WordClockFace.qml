import QtQuick
import QtQuick.Effects
import Quickshell
import "WordClock.js" as WC

// The clock face, Nixie style: unlit letters sit faint on a dot grid, lit
// words glow from behind in the theme's colors. Static: nothing moves.
Item {
  id: face

  property string lang: "en"
  property var palette: ({})
  property string fontFamily: "JetBrainsMono Nerd Font"
  property bool showMinuteDots: true
  property bool showFooter: true
  // Palette key used for each kind of word.
  property var roles: ({ intro: "accent", minute: "accent", hour: "accent", tail: "accent" })
  // 0..1: how strongly the halo shows.
  property real glow: 1.0
  // Thin single-stroke face for the lit glyphs, like a nixie cathode wire.
  property string wireFont: "Adwaita Sans"
  property int wireWeight: Font.Normal
  property int coreWeight: Font.ExtraLight

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  readonly property var def: WC.languages[lang]
  readonly property var letters: WC.letters(lang)
  readonly property var mask: WC.maskFor(lang, WC.wordsFor(lang, clock.date))
  readonly property int dots: clock.date.getMinutes() % 5
  readonly property int slot: Math.floor(clock.date.getMinutes() / 5)

  readonly property int cols: def.cols
  readonly property int rows: def.rows.length
  // Grid rows plus room for the corner dots above and the footer below.
  readonly property real cell: Math.min(width * 0.78 / cols, height * 0.92 / (rows + 3.4))

  function color(key) { return palette[key] || palette.accent || "#ffffff" }
  function roleColor(role) { return color(roles[role]) }
  function mix(a, b, t) {
    var ca = Qt.color(a), cb = Qt.color(b)
    return Qt.rgba(ca.r + (cb.r - ca.r) * t, ca.g + (cb.g - ca.g) * t, ca.b + (cb.b - ca.b) * t, 1)
  }
  // A hot core: lit glyphs lean toward white, the halo keeps the pure color.
  function core(c) { return mix(c, "#ffffff", 0.6) }
  function hot(c) { return mix(c, "#ffffff", 0.18) }

  readonly property color dimColor: mix(palette.background, palette.foreground, 0.16)
  readonly property color dotColor: mix(palette.background, palette.foreground, 0.09)

  readonly property real gx: (width - cell * cols) / 2
  readonly property real gy: (height - cell * (rows + 3.4)) / 2 + cell * 0.7
  readonly property real gw: cell * cols
  readonly property real gh: cell * rows

  readonly property real dotSize: Math.max(6, cell * 0.16)
  readonly property real dotInset: cell * 0.5
  readonly property real stepGap: cell * 0.18
  readonly property real stepW: (gw - stepGap * 11) / 12
  readonly property real footerY: gy + gh + cell * 1.1
  readonly property real textY: gy + gh + cell * 1.6

  function dotX(i) { return (i % 2 === 0 ? gx - dotInset : gx + gw + dotInset) - dotSize / 2 }
  function dotY(i) { return (i < 2 ? gy - dotInset : gy + gh + dotInset) - dotSize / 2 }

  Canvas {
    id: dotGrid
    anchors.fill: parent
    onPaint: {
      var ctx = getContext("2d")
      ctx.reset()
      ctx.fillStyle = face.dotColor
      var r = Math.max(1.5, face.cell * 0.035)
      var x0 = face.gx - Math.ceil(face.gx / face.cell) * face.cell
      var y0 = face.gy - Math.ceil(face.gy / face.cell) * face.cell
      for (var y = y0; y <= height; y += face.cell) {
        for (var x = x0; x <= width; x += face.cell) {
          ctx.beginPath()
          ctx.arc(x, y, r, 0, Math.PI * 2)
          ctx.fill()
        }
      }
    }
    Connections {
      target: face
      function onDotColorChanged() { dotGrid.requestPaint() }
      function onCellChanged() { dotGrid.requestPaint() }
      function onGxChanged() { dotGrid.requestPaint() }
      function onGyChanged() { dotGrid.requestPaint() }
    }
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
  }

  // Everything that is off.
  Item {
    anchors.fill: parent

    Repeater {
      model: face.letters.length

      Text {
        required property int index
        visible: face.mask[index] === ""
        x: face.gx + (index % face.cols) * face.cell
        y: face.gy + Math.floor(index / face.cols) * face.cell
        width: face.cell
        height: face.cell
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
        text: face.letters[index]
        font.family: face.fontFamily
        font.pixelSize: face.cell * 0.5
        color: face.dimColor
      }
    }

    Repeater {
      model: face.showMinuteDots ? 4 : 0

      Rectangle {
        required property int index
        visible: index >= face.dots
        x: face.dotX(index)
        y: face.dotY(index)
        width: face.dotSize
        height: face.dotSize
        radius: face.dotSize / 2
        color: face.dimColor
      }
    }

    Repeater {
      model: face.showFooter ? 12 : 0

      Rectangle {
        required property int index
        visible: index > face.slot
        x: face.gx + index * (face.stepW + face.stepGap)
        y: face.footerY
        width: face.stepW
        height: face.cell * 0.26
        radius: face.cell * 0.06
        color: face.dimColor
      }
    }

    Text {
      visible: face.showFooter
      x: face.gx + face.gw - width
      y: face.textY
      textFormat: Text.PlainText
      text: Qt.locale().toString(clock.date, "ddd dd MMM").toUpperCase()
      font.family: face.fontFamily
      font.pixelSize: face.cell * 0.34
      font.letterSpacing: face.cell * 0.04
      color: face.palette.muted
    }
  }

  // Everything that is on; this layer is what the halo is blurred from.
  Item {
    id: lit
    anchors.fill: parent
    z: 2

    Repeater {
      model: face.letters.length

      Text {
        required property int index
        readonly property string role: face.mask[index]
        visible: role !== ""
        x: face.gx + (index % face.cols) * face.cell
        y: face.gy + Math.floor(index / face.cols) * face.cell
        width: face.cell
        height: face.cell
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
        text: face.letters[index]
        font.family: face.wireFont
        font.pixelSize: face.cell * 0.76
        font.weight: face.wireWeight
        color: role === "" ? "transparent" : face.roleColor(role)
      }
    }

    Repeater {
      model: face.letters.length

      Text {
        required property int index
        readonly property string role: face.mask[index]
        visible: role !== ""
        x: face.gx + (index % face.cols) * face.cell
        y: face.gy + Math.floor(index / face.cols) * face.cell
        width: face.cell
        height: face.cell
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        textFormat: Text.PlainText
        text: face.letters[index]
        font.family: face.wireFont
        font.pixelSize: face.cell * 0.76
        font.weight: face.coreWeight
        color: role === "" ? "transparent" : face.core(face.roleColor(role))
      }
    }

    Repeater {
      model: face.showMinuteDots ? 4 : 0

      Rectangle {
        required property int index
        visible: index < face.dots
        x: face.dotX(index)
        y: face.dotY(index)
        width: face.dotSize
        height: face.dotSize
        radius: face.dotSize / 2
        color: face.hot(face.roleColor("hour"))
      }
    }

    Repeater {
      model: face.showFooter ? 12 : 0

      Rectangle {
        required property int index
        visible: index <= face.slot
        x: face.gx + index * (face.stepW + face.stepGap)
        y: face.footerY
        width: face.stepW
        height: face.cell * 0.26
        radius: face.cell * 0.06
        color: face.hot(face.roleColor("hour"))
      }
    }

    Text {
      visible: face.showFooter
      x: face.gx
      y: face.textY
      textFormat: Text.PlainText
      text: Qt.formatTime(clock.date, "HH:mm")
      font.family: face.wireFont
      font.pixelSize: face.cell * 0.4
      font.weight: face.wireWeight
      font.letterSpacing: face.cell * 0.04
      color: face.hot(face.roleColor("hour"))
    }
  }

  // Tight halo close to the glyphs, then a wide one that spills onto the dots.
  MultiEffect {
    anchors.fill: lit
    source: lit
    z: 1
    blurEnabled: true
    blur: 0.6
    blurMax: 32
    opacity: 1.0 * face.glow
  }

  MultiEffect {
    anchors.fill: lit
    source: lit
    z: 0
    blurEnabled: true
    blur: 1.0
    blurMax: 64
    brightness: 0.5
    colorization: 0.6
    colorizationColor: face.roleColor("hour")
    opacity: 1.0 * face.glow
  }
}
